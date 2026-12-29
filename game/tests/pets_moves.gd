extends Sheet
## A cat or a dog alone on a floor of its own, moved by src/pets.gd itself: sheets of its steps from the side, before and behind, what else it does, and in numbers how far a standing paw slides,
## whether it sinks into the ground or hangs over it.
##   W=1200 H=900 sh tools/run.sh bot=pets_moves out=C:/folder [kind=cat coat=tabby] [only=slide,shape,walk,run,turn,rest,leap | only=ways [place=0] | only=village with W=2560 H=1440] [log=1: over a log seat, up=1: up on its bench or crate] [raw=1: the movements alone, without src/paws.gd]

const Y := 60.0
const MID := Vector3(150, Y, 0)
var q: Pets.Pet
var raw := false
var turning := 0.0
var mv := 0.0

func dress(kind: String, coat: String) -> void:
	if q and q.fig: q.fig.queue_free()
	q = Pets.Pet.new()
	q.kind = kind
	q.coat = coat
	q.who = Pets.list[0].who
	q.fig = Fig.new()
	q.fig._build(Fig.src(kind), ["%s_%s" % [kind, coat]])
	(q.fig.parts["%s_%s" % [kind, coat]] as MeshInstance3D).set_instance_shader_parameter("fur", 1.0)
	Pets.it.add_child(q.fig)
	put(0.0)

func put(z: float, yaw := 0.0) -> void:
	q.x = MID.x
	q.y = Y
	q.z = z
	q.level = Y
	q.yaw = yaw
	q.d = 8.0
	q.speed = 0.0
	mv = 0.0
	turning = 0.0
	q.does = "idle"
	q.sink = 0.0
	if q.fig.paws: q.fig.paws.loose()

## One sixtieth of a second of it, as src/pets.gd would have it go.
func on_it_goes(dt := S) -> void:
	q.yaw += turning * dt
	q.speed = mv
	q.x += sin(q.yaw) * mv * dt
	q.z += cos(q.yaw) * mv * dt
	if not raw:
		Pets._show(q, dt, main.hero)
		return
	var f := q.fig
	f.position = Vector3(q.x, q.y, q.z)
	f.rotation.y = q.yaw
	var n: String = q.does if mv < 0.12 else gait()
	f.low.mix(n, 1.0, dt, 9.0)
	if mv >= 0.12: Paws.of(f).gait(n, mv, dt)
	f.low.advance(dt)
	f.sample()
	f.write()
	if q.kind == "cat": Paws.of(f).smooth()

func gait() -> String:
	if q.kind == "dog": return "run" if mv > 3.3 else "trot" if mv > 1.35 else "walk"
	return "run" if mv > 1.3 else "walk"

func cycle() -> float:      ## seconds of one round of its legs at this pace
	var s: Dictionary = Paws.of(q.fig).step[gait()]
	return float(s.t) * float(s.v) / mv

## a: round it from before (0) by its left (PI / 2); lit from the game's own sun
func look_at_it(a: float, far: float, high: float, at: float, fov: float) -> void:
	var c := Vector3(q.x, Y + at, q.z)
	main.free_eye = true
	main.cam.fov = fov
	main.cam.look_at_from_position(c + Vector3(sin(q.yaw + a) * far, high, cos(q.yaw + a) * far), c)
	Fig.look_from(main.cam.global_transform)
	RenderingServer.global_shader_parameter_set("uEye", main.cam.global_position)
	RenderingServer.global_shader_parameter_set("uHero", main.hero.p)

func film(name_: String, n: int, every: float, a: float, o := {}) -> void:
	var w: int = o.get("w", 600)
	var h: int = o.get("h", 450)
	var cols: int = o.get("cols", 4)
	var sheet: Image
	var due := 0.0
	for i in n:
		due += every if i else 0.0
		while due > S * 0.5:
			if o.has("each"): o.each.call()
			on_it_goes()
			due -= S
		look_at_it(a, o.get("far", 4.0), o.get("high", 0.5), o.get("at", 0.15), o.get("fov", 10.0))
		for j in 2: await RenderingServer.frame_post_draw
		var m := get_viewport().get_texture().get_image()
		var k := maxf(w / float(m.get_width()), h / float(m.get_height()))
		if k < 1.0: m.resize(roundi(m.get_width() * k), roundi(m.get_height() * k), Image.INTERPOLATE_LANCZOS)
		if sheet == null: sheet = Image.create_empty(w * mini(n, cols), h * ceili(n / float(cols)), false, m.get_format())
		sheet.blit_rect(m, Rect2i((m.get_width() - w) / 2, (m.get_height() - h) / 2, w, h), Vector2i(i % cols * w, i / cols * h))
	sheet.save_png("%s/%s.png" % [out, name_])

# ---------------------------------------------------------------- in numbers

## The soles: for each foot the points of the skin that lie lowest under it, as [bones, weights, where] of each.
func soles() -> Dictionary:
	var S_: Fig.Src = q.fig.S
	var a: Array = (S_.meshes["%s_%s" % [q.kind, q.coat]] as Mesh).surface_get_arrays(0)
	var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var B: PackedInt32Array = a[Mesh.ARRAY_BONES]
	var W: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
	var k := B.size() / P.size()
	var o := {}
	for n: String in ["fL", "hR", "fR", "hL"]:
		var bones := [S_.at[n + "_ft"], S_.at.get(n + "_to", -1)]
		var L := []
		for i in P.size():
			var w := 0.0
			for j in k: if S_.skin.get_bind_bone(B[i * k + j]) in bones: w += W[i * k + j]
			if w > 0.7: L.append(i)
		L.sort_custom(func(x: int, y: int) -> bool: return P[x].y < P[y].y)
		o[n] = L.slice(0, 14).map(func(i: int) -> Array:
			var bs := []
			for j in k: if W[i * k + j] > 0.0: bs.append([B[i * k + j], W[i * k + j]])
			return [P[i], bs])
	return o

func places(so: Array) -> PackedVector3Array:
	var o := PackedVector3Array()
	var f := q.fig
	for s: Array in so:
		var p := Vector3.ZERO
		for b: Array in s[1]: p += (f.sk.get_bone_global_pose(f.S.skin.get_bind_bone(b[0])) * (f.S.skin.get_bind_pose(b[0]) * (s[0] as Vector3))) * float(b[1])
		o.append(f.global_transform * p)
	return o

const TOUCH := 0.004
func slide(speed: float, turn := 0.0) -> void:
	put(0.0)
	var so := soles()
	mv = speed
	turning = turn
	main.free_eye = true
	look_at_it(PI / 2, 4.0, 0.5, 0.15, 10.0)
	for i in 90:
		look_at_it(PI / 2, 4.0, 0.5, 0.15, 10.0)
		on_it_goes()
	var was := {}
	var stood := {}
	var each := []       # how far a foot slid while it stood, one number a stance
	var long := []
	var flat := 0.0      # and between the time it comes down and the time it lifts
	var least := 1e9
	var over := 0.0      # the highest the lowest foot is
	var top := {"f": 0.0, "h": 0.0}
	var fast := 0.0
	var T := roundi(maxf(4.0, cycle() * 6.0) / S)
	for i in T:
		look_at_it(PI / 2, 4.0, 0.5, 0.15, 10.0)
		on_it_goes()
		var low := 1e9
		for n: String in so:
			var p := places(so[n])
			var m := 1e9
			for v in p: m = minf(m, v.y - Y)
			low = minf(low, m)
			least = minf(least, m)
			top[n[0]] = maxf(top[n[0]], m)
			var d := 0.0
			var c := 0
			if was.has(n):
				for j in p.size():
					if p[j].y - Y < TOUCH and was[n][j].y - Y < TOUCH:
						d += Vector2(p[j].x - was[n][j].x, p[j].z - was[n][j].z).length()
						c += 1
			if c:
				d /= c
				fast = maxf(fast, d / S)
				if not stood.has(n): stood[n] = [0.0, 0, []]
				stood[n][0] += d
				stood[n][1] += 1
				stood[n][2].append(d)
			elif stood.has(n):
				if stood[n][1] > 3:
					each.append(stood[n][0])
					long.append(stood[n][1])
					var a: Array = stood[n][2]
					for j in range(int(a.size() * 0.15), ceili(a.size() * 0.85)): flat += a[j]
				stood.erase(n)
			was[n] = p
		over = maxf(over, low)
	var sum := 0.0
	var most := 0.0
	var st := 0.0
	for d: float in each:
		sum += d
		most = maxf(most, d)
	for d: int in long: st += d
	var c := cycle()
	print("SLIDE %s%s %.2f m/s turn %.1f: a paw slides %.1f mm while it stands (most %.1f, fastest %.2f m/s; %.1f in the middle seven tenths of it), stands %.0f%% of a round of %.2f s, a step %.0f cm; lowest %.1f mm, all paws up to %.1f mm off the ground, lifts fore %.0f hind %.0f mm; %d steps" % [
		q.kind, " raw" if raw else "", speed, turn, 1000.0 * sum / maxi(1, each.size()), 1000.0 * most, fast, 1000.0 * flat / maxi(1, each.size()), 100.0 * st / maxi(1, each.size()) * S / c, c, c * speed * 100.0, least * 1000.0, over * 1000.0, top.f * 1000.0, top.h * 1000.0, each.size()])

# ---------------------------------------------------------------- what is played

## One of the village's own on its way from place to place, 6 m off through the game's lens, cut out at the size it has on a screen 1440 high (H=1440).
func village() -> void:
	var p: Dictionary = Village.places.filter(func(o): return int(o.i) == int(main.args.get("place", "0")))[0]
	Play.S.day.t = 11.0
	await tp(p.focus[0] + 14.0, p.focus[1] + 6.0, p.focus[0], p.focus[1])
	var kind: String = main.args.get("kind", "cat")
	var has := func(o: Pets.Pet) -> bool: return o.kind == kind and o.v.i == int(p.i)
	await until(func(): return Pets.list.any(func(o): return has.call(o) and o.v.on), 20.0)
	await secs(2.0)
	q = Pets.list.filter(has)[0]
	Sky3.to(11.0)
	Sky3.pace = 0.0
	main.hud.visible = false
	var c0 := Vector2(p.focus[0], p.focus[1])
	var way := []      # a free stretch of 5 m in the middle of the place, under the open sky
	for i in 400:
		var a := c0 + Vector2(sin(i * 2.4), cos(i * 2.4)) * (2.0 + i * 0.03)
		var b := a + Vector2(sin(i * 1.7), cos(i * 1.7)) * 5.0
		if q.v.net.is_free(a.x, a.y) and q.v.net.is_free(b.x, b.y) and q.v.net.clear(a, b) and q.logs.any(func(l: Array) -> bool: return (l[0] as Vector2).distance_to(b.lerp(a, 0.5)) < 0.4) == (main.args.get("log", "") != "") and not range(11).any(func(j: int) -> bool: return main.args.get("log", "") == "" and Pets._in_log(q, a.lerp(b, j * 0.1))) and not q.v.who.any(func(w: Folk.Soul) -> bool: return w.home != null and (Vector2(w.home.x, w.home.z).distance_to(a) < 6.0 or Vector2(w.home.x, w.home.z).distance_to(b) < 6.0)):
			way = [a, b]
			break
	if way.is_empty():
		print("no free stretch there")
		return
	q.leap = -1.0
	q.up = 0.0
	q.x = way[0].x
	q.z = way[0].y
	q.y = Pets._floor(q)
	q.level = q.y
	q.yaw = atan2(way[1].x - q.x, way[1].y - q.z)
	q.st = "go" if q.kind == "cat" else "with"
	q.does = "idle"
	Pets._stop(q)
	Pets._off(q, way[1], Pets.CAT.walk if q.kind == "cat" else Pets.DOG.walk)
	for i in 170 if main.args.has("log") else 70: main.step(1.0 / 60.0)
	if main.args.has("up"):      # up on the highest of its places, from a step before it
		Pets._stop(q)
		q.spot = 0
		for i in q.spots.size(): if q.spots[i][2] > q.spots[q.spot][2]: q.spot = i
		var s: Array = q.spots[q.spot]
		var at := q.v.net.place(q.v.net.near(s[0], s[1], 1.9))
		var from := at
		for k in 16: if q.v.net.is_free(at.x + sin(k * 0.39) * 1.5, at.y + cos(k * 0.39) * 1.5) and q.v.net.clear(at, at + Vector2(sin(k * 0.39), cos(k * 0.39)) * 1.5): from = at + Vector2(sin(k * 0.39), cos(k * 0.39)) * 1.5
		q.x = from.x
		q.z = from.y
		q.y = Pets._floor(q)
		q.level = q.y
		Pets._off(q, at, Pets.CAT.walk)
		q.yaw = atan2(at.x - q.x, at.y - q.z)
		for i in 600:
			main.step(1.0 / 60.0)
			if Pets._there(q) and q.t < 0.35: break
	var sheet: Image
	var side := NAN
	for i in 8:
		for j in (6 if main.args.has("log") or main.args.has("up") else 8) if i else 1:
			main.step(1.0 / 60.0)
		if is_nan(side):      # from whichever side nothing stands between
			var most := -1.0
			for k in 16:
				var free := 0.0
				for d in 12: if q.v.net.is_free(q.x + sin(k * TAU / 16.0) * (d * 0.5 + 0.5), q.z + cos(k * TAU / 16.0) * (d * 0.5 + 0.5)): free += 1.0
				free -= 1.5 * absf(cos(k * TAU / 16.0 - q.yaw))
				if free > most:
					most = free
					side = k * TAU / 16.0
		var c := Vector3(q.x, q.y + 0.15, q.z)
		for j in 2:
			main.free_eye = true
			main.cam.fov = 54.0
			main.cam.look_at_from_position(c + Vector3(sin(side) * 5.8, 1.7, cos(side) * 5.8), c)
			Fig.look_from(main.cam.global_transform)
			RenderingServer.global_shader_parameter_set("uEye", main.cam.global_position)
			await RenderingServer.frame_post_draw
		var m := get_viewport().get_texture().get_image()
		if sheet == null:
			sheet = Image.create_empty(640 * 4, 480 * 2, false, m.get_format())
			m.save_jpg("%s/village_whole.jpg" % out, 0.92)
		sheet.blit_rect(m, Rect2i((m.get_width() - 640) / 2, (m.get_height() - 480) / 2, 640, 480), Vector2i(i % 4 * 640, i / 4 * 480))
	sheet.save_png("%s/village.png" % out)
	say("  %s, %s at %.2f m/s, %.1f m of its way left" % [q.key(), q.st, q.speed, q.path[q.path.size() - 1].distance_to(q.at()) if q.path.size() else 0.0])

## Every cat of a village sent from each of its places to each other, reckoned without being drawn: does it come there, in how long, how often does it leap?
func ways() -> void:
	var p: Dictionary = Village.places.filter(func(o): return int(o.i) == int(main.args.get("place", "0")))[0]
	await tp(p.focus[0] + 25.0, p.focus[1] + 6.0, p.focus[0], p.focus[1])
	await until(func(): return Pets.list.any(func(o): return o.v.i == int(p.i) and o.v.on and o.kind == "cat" and o.spots.size() > 0), 20.0)
	for o: Pets.Pet in Pets.list.filter(func(o: Pets.Pet) -> bool: return o.kind == "cat" and o.v.i == int(p.i) and o.v.on):
		var n := 0
		var leaps := 0
		var lost := 0
		var spots := o.spots.duplicate()
		for a in spots.size():
			for b in spots.size():
				if a == b or not (spots[a] in o.spots and spots[b] in o.spots): continue
				Pets._stop(o)
				Pets._lie_at(o, o.spots.find(spots[a]))
				o.leap = -1.0
				o.over = 0.0
				o.d = 20.0
				o.speed = 0.0
				Pets._on(o, Pets.CAT.walk)
				o.spot = o.spots.find(spots[b])
				Pets._stop(o)
				if o.leap < 0.0: Pets._head_for(o)
				var t := 0.0
				var here := 0
				var long := 0.0
				var last := o.at()
				while t < 240.0 and (o.st == "go" or o.leap >= 0.0):
					Pets._found = false
					t += 1.0 / 30.0
					o.ask -= 1.0 / 30.0
					o.t -= 1.0 / 30.0
					var was := o.leap
					if o.leap >= 0.0: Pets._leaping(o, 1.0 / 30.0)
					else:
						Pets._cat(o, 1.0 / 30.0, main.hero)
						if o.leap < 0.0: Pets._go(o, 1.0 / 30.0)
						if o.up <= 0.0 and o.leap < 0.0: o.y = Pets._floor(o)
					if was < 0.0 and o.leap >= 0.0: here += 1
					long += o.at().distance_to(last)
					last = o.at()
				n += 1
				leaps += here
				if o.st == "go" or here > 6:
					lost += 1
					print("  %s: from %d to %d: %s after %.0f s, %d leaps, %.0f m gone, %.1f m from it, leg %d of %d, at %s" % [o.key(), a, b, o.st, t, here, long, o.at().distance_to(Vector2(spots[b][0], spots[b][1])), o.pi, o.path.size(), o.at()])
		print("WAYS %s: %d of %d ways end where they should, %d leaps" % [o.key(), n - lost, n, leaps])
		if lost: faults += 1

func play() -> void:
	if main.args.get("only", "") == "ways":
		await ways()
		return
	if main.args.get("only", "") == "village":
		await village()
		return
	var h: Hero = main.hero
	stage(MID, 30.0)
	for i in range(-150, 151):      # a mark each tenth of a metre, a broad one each half
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(3.0, 0.002, 0.012 if i % 5 == 0 else 0.004)
		m.mesh = b
		var g := StandardMaterial3D.new()
		g.albedo_color = Color("8d7551")
		m.material_override = g
		m.position = MID + Vector3(0, 0.0, i * 0.1)
		main.add_child(m)
	Paws.stage = func(_x: float, _z: float) -> float: return Y
	Sky3.to(11.0)
	Sky3.pace = 0.0
	main.hud.visible = false
	h.fixed = {"x": MID.x - 9.0, "y": Y, "z": MID.z + 9.0, "yaw": -1.57, "clip": "idle"}
	for i in 4: main.step(S)
	raw = main.args.has("raw")
	var kind: String = main.args.get("kind", "cat")
	var coats: Array = [main.args.coat] if main.args.has("coat") else Pets.COATS[kind]
	dress(kind, coats[0])
	var big := 1.0 if kind == "cat" else 1.9
	var D: Dictionary = Pets.CAT if kind == "cat" else Pets.DOG
	print("GAITS %s" % [Paws.of(q.fig).step])
	if on("slide"):
		for r: bool in [true, false]:
			raw = r
			for v: float in [0.35, D.walk, D.get("trot", 1.2), D.run]: slide(v)
			slide(D.walk, 1.5)
		raw = main.args.has("raw")
	if on("shape"):
		for c: String in coats:
			dress(kind, c)
			for i in 60: on_it_goes()
			await _round(c, big)
	dress(kind, coats[0])
	for g: String in ["walk", "run"]:
		if not on(g): continue
		mv = D[g]
		for v: Array in [["side", PI / 2, 0.25], ["front", 0.0, 0.35], ["back", PI, 0.6]]:
			put(0.0)
			mv = D[g]
			for i in 80: on_it_goes()
			await film("%s_%s%s" % [g, v[0], "_raw" if raw else ""], 8, cycle() / 8.0, v[1], {"high": v[2], "fov": 9.5 * big, "at": 0.15 * big, "w": 800, "h": 600})
	if on("turn"):
		put(0.0)
		mv = D.walk
		for i in 60: on_it_goes()
		turning = 2.2
		await film("turn", 8, 0.12, 2.2, {"high": 1.6, "fov": 11.0 * big, "at": 0.12 * big, "w": 800, "h": 600})
	if on("rest"):
		for n: String in ["idle", "sit", "sleep", "pat", "graze"]:
			if not q.fig.has_clip(n): continue
			put(0.0)
			q.does = n
			for i in 90: on_it_goes()
			for v: Array in [["side", PI / 2, 0.3], ["front", 0.55, 0.7]]:
				await film("%s_%s" % [n, v[0]], 4, 0.7, v[1], {"high": v[2], "fov": 9.5 * big, "at": 0.15 * big, "w": 800, "h": 600})
	if on("leap"):
		for up: float in [0.8, -0.8]:
			put(0.0)
			q.y = Y + (0.8 if up < 0.0 else 0.0)
			q.level = q.y
			for i in 30: on_it_goes()
			q.was = Vector3(q.x, q.y, q.z)
			q.to = Vector3(q.x, q.y + up, q.z + 1.0)
			q.leap = 0.0
			q.up = 0.8 if up > 0.0 else 0.0
			var c := Vector3(q.x, Y + 0.5, q.z + 0.5)
			var sheet: Image
			for i in 10:
				for j in 2 if i else 0:
					if q.leap >= 0.0: Pets._leaping(q, S)
					else: q.speed = 0.0
					Pets._show(q, S, h)
				main.free_eye = true
				main.cam.fov = 24.0
				main.cam.look_at_from_position(c + Vector3(4.0, 0.3, 0.0), c)
				Fig.look_from(main.cam.global_transform)
				for j in 2: await RenderingServer.frame_post_draw
				var m := get_viewport().get_texture().get_image()
				m.resize(roundi(m.get_width() * 600.0 / m.get_height()), 600, Image.INTERPOLATE_LANCZOS)
				if sheet == null: sheet = Image.create_empty(640 * 5, 1200, false, m.get_format())
				sheet.blit_rect(m, Rect2i((m.get_width() - 640) / 2, 0, 640, 600), Vector2i(i % 5 * 640, i / 5 * 600))
			sheet.save_png("%s/leap_%s.png" % [out, "up" if up > 0.0 else "down"])

## All round it as it stands.
func _round(c: String, big: float) -> void:
	var sheet: Image
	var i := 0
	for v: Array in [[PI / 2, 0.25], [0.75, 0.55], [0.0, 0.3], [PI, 0.8], [2.4, 1.0], [-PI / 2 + 0.3, 2.6]]:
		look_at_it(v[0], 4.0, v[1], 0.17 * big, 9.0 * big)
		for j in 2: await RenderingServer.frame_post_draw
		var m := get_viewport().get_texture().get_image()
		if sheet == null: sheet = Image.create_empty(m.get_width() * 3, m.get_height() * 2, false, m.get_format())
		sheet.blit_rect(m, Rect2i(0, 0, m.get_width(), m.get_height()), Vector2i(i % 3 * m.get_width(), i / 3 * m.get_height()))
		i += 1
	sheet.save_png("%s/shape_%s.png" % [out, c])
