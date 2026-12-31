extends "res://tests/tries_plans.gd"
## The ten builds tried out: does a save keep them, does anything fall, can he walk through them, does one see out where there is no window, what do they cost the card.
##   GODOT="--fixed-fps 60" T=110 sh tools/run.sh ground=build bot=tries_test only=hut,long part=save,falls,walk,leaks most=100
##   W=3440 H=1440 T=110 sh tools/run.sh ground=build bot=tries_test part=cost most=100      (in real time, the card free)

func play() -> void:
	main.building(false)
	var parts_: PackedStringArray = str(main.args.get("part", "save,falls,walk,leaks")).split(",")
	for q: String in ["step", "post", "gap", "foot", "low", "stone"]:
		if q in parts_:
			await call("_" + q)
			return
	for name_: String in str(main.args.get("only", ",".join(ALL))).split(","):
		if not has_method("_" + name_): continue
		build(name_)
		await tp(O.x + man.x, O.z + man.z, O.x, O.z)
		var bare := {}
		if "cost" in parts_: bare = await _cost()
		stand_all()
		say("== %s: %d pieces, %d not laid" % [name_, Build.parts.size(), lost])
		for q in parts_: match q:
			"save": _save()
			"falls": await _falls()
			"walk": await _walk()
			"leaks": _leaks()
			"cost":
				await secs(1.0)
				var c := await _cost()
				say("   cost: card %.2f ms, %.2f of it the build; processor %.2f, %.2f of it the build; %d drawn at once" % [c.gpu, c.gpu - bare.gpu, c.cpu, c.cpu - bare.cpu, c.calls])

# ---- a save

## A piece as the next start should have it again, place and turn apart.
func _as_is(p: Build.Piece) -> Dictionary:
	var L: Array = p.lean.more.map(func(q: Array) -> String: return str((q[1] as Transform3D).origin.snapped(Vector3.ONE * 0.05)))
	L.sort()
	return {"look": p.v, "pushed": p.out, "cut": str((p.K0.cut.top as Vector4).snapped(Vector4.ONE * 0.02)) if p.K0.cut != null else "-", "bay": p.bay.key() if p.bay != null else "-", "ends": p.ends, "held": roundi(p.h / 4.0), "trims": p.trim.size(), "drawn besides": str(L)}

func _save() -> void:
	Build._see_openings(true)      # the frames round a stair's opening come some frames later
	var A := []
	for p in Build.parts: A.append([p.k, p.at, p.a, _as_is(p)])
	var text := JSON.stringify(Build.save())      # as the file has it
	Build.clear()
	var t := Time.get_ticks_usec()
	Build.load_saved(JSON.parse_string(text))
	var ms := (Time.get_ticks_usec() - t) / 1000.0
	var bad := 0
	for i in A.size():
		var p: Build.Piece = Build.parts[i] if i < Build.parts.size() else null
		if p == null or p.k != A[i][0] or p.at.distance_to(A[i][1]) > 0.02 or absf(wrapf(p.a - A[i][2], -PI, PI)) > 0.01:
			say("!! read otherwise: %s at %s is now %s" % [A[i][0], (A[i][1] - O).snapped(Vector3.ONE * 0.01), told_of(p) if p else "nothing"])
			return
		var now := _as_is(p)
		var other := now.keys().filter(func(k: String) -> bool: return str(now[k]) != str(A[i][3][k]))
		if other.is_empty(): continue
		bad += 1
		if bad <= 6: say("   %s was %s and is %s" % [told_of(p), other.map(func(k: String) -> String: return "%s %s" % [k, A[i][3][k]]), other.map(func(k: String) -> String: return str(now[k]))])
	if bad: say("!! save: %d pieces are not as they stood" % bad)
	say("   save: %d pieces, %d otherwise than before; %d letters, read in %.0f ms" % [A.size(), bad, text.length(), ms])

# ---- what falls

func _falls() -> void:
	var was := {}
	for p in Build.parts: was[p.id] = told_of(p)
	var weak := Build.parts.filter(func(p: Build.Piece) -> bool: return p.K.thing == "" and p.h < 12.0).size()
	await secs(4.0)
	for p in Build.parts: was.erase(p.id)
	if was: say("!! %d fell of themselves: %s" % [was.size(), was.values()])
	else: say("   falls: nothing; %d pieces are held by less than 12 of 100" % weak)

func told_of(p: Build.Piece) -> String: return "%s %s" % [p.k, (p.at - O).snapped(Vector3.ONE * 0.1)]

# ---- a walk

func _walk() -> void:
	if walk.is_empty(): return
	await tp(O.x + walk[0].x, O.z + walk[0].z, O.x, O.z)
	var came := 1
	for i in range(1, walk.size()):
		var to: Vector3 = walk[i]
		var ok := await _leg(O.x + to.x, O.z + to.z)
		var hp: Vector3 = h().p - O
		if not ok:
			var by := Build.near(h().p.x, h().p.z, 1.3).filter(func(p: Build.Piece) -> bool: return p.y > h().p.y - 1.0 and p.y < h().p.y + 1.9 and not p.K.fam in ["F", "f"]).map(told_of)
			say("!! stuck on the way to %s, at %s, he is offered '%s'; doors open %s; round him %s" % [to, hp.snapped(Vector3.ONE * 0.01), label(), Build.near(h().p.x, h().p.z, 1.6).filter(func(p: Build.Piece) -> bool: return p.K.leaf).map(func(p: Build.Piece) -> Array: return [p.open, p.inward]), by.slice(0, 7)])
			await pic("walk_%d" % i)
			h().p = O + to
		elif absf(hp.y - to.y) > 0.75: say("!! came to %s but stands at %.2f" % [to, hp.y])
		else: came += 1
	say("   walk: %d of %d places reached" % [came, walk.size()])

func _leg(x: float, z: float) -> bool:
	var best := 1e9
	var idle_ := 0
	key(KEY_W)
	for n in 600:
		look(x, z)
		await step()
		if dist(x, z) < 0.4: break
		if label().begins_with("Open"): tap(KEY_E)
		if dist(x, z) < best - 0.05:
			best = dist(x, z)
			idle_ = 0
		else: idle_ += 1
		if idle_ > 50: break
	key(KEY_W, false)
	await step(3)
	return dist(x, z) < 0.7

# ---- where one sees out

## From where he stands inside, a look in every direction against what is drawn of the pieces (24 m far: the great hall is 16 long, and with 12 its far gable counted as open): what goes out through no window and no door is a crack. Told by where it goes out, the widest first.
func _leaks() -> void:
	var t0 := Time.get_ticks_msec()
	var out_ := {}
	for w: Vector3 in walk:
		var o := O + w + Vector3(0, 1.6, 0)
		var walls := 0      # he is indoors when there is a wall nearly all round him
		for i in 12:
			var d := Vector3(sin(i * TAU / 12.0), 0, cos(i * TAU / 12.0))
			if Build.near(o.x, o.z, 12.0).any(func(p: Build.Piece) -> bool: return p.K.fam == "W" and p.k != "half" and Build.ray(p, o, d, 0.0, 14.0, 0.3) < 14.0): walls += 1
		if walls < 11: continue
		var R := Build.near(o.x, o.z, 24.0).filter(func(p: Build.Piece) -> bool: return p.K.thing == "" and p.mesh != null and not p.K.fam in ["N", "U"])
		for i in 2600:
			var y := 1.0 - 2.0 * (i + 0.5) / 2600.0
			if y < -0.35: break
			var a := i * 2.39996
			var d := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
			var near_: Build.Piece = null
			var at := 26.0
			var hit := false
			for p: Build.Piece in R:
				if p.k in ["window", "door", "gate"]:      # out through its opening
					var wide := Gate.WIDE if p.k == "gate" else 0.75
					var lo := p.inv * o
					var ld := p.inv.basis * d
					var t := (Dress.out(p) - lo.z) / ld.z if absf(ld.z) > 0.001 else -1.0
					var on := lo + ld * t if t > 0.0 else Vector3(9, 0, 0)
					if absf(on.x) < wide and on.y > -0.1 and on.y < (Gate.HIGH if p.k == "gate" else 2.35):
						hit = true
						break
				var b := Build.ray(p, o, d, 0.0, 26.0, 0.45)
				if b > 25.9: continue
				if Build.touch(p, o, d, 26.0) < 25.9:
					hit = true
					break
				if p.K.fam in ["R", "r", "H", "V", "W", "G"] and b < at:
					at = b
					near_ = p
			if hit: continue
			var e := (o + d * (at + 0.4) - O).snapped(Vector3.ONE * 0.5)
			if not out_.has(e): out_[e] = [0, near_, w, d]
			out_[e][0] += 1
	var L := out_.keys()
	L.sort_custom(func(a: Vector3, b: Vector3) -> bool: return out_[a][0] > out_[b][0])
	say("   leaks: %d places, in %.1f s" % [L.size(), (Time.get_ticks_msec() - t0) / 1000.0])
	for e: Vector3 in L.slice(0, int(main.args.get("tell", "8"))): say("     %d looks out by %s, near %s, from %s" % [out_[e][0], e, told_of(out_[e][1]) if out_[e][1] else "nothing", out_[e][2]])

# ---- what it costs

func _cost() -> Dictionary:
	var id := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(id, true)
	main.hud.visible = false
	main.free_eye = true
	var e: Array = eyes.a
	var o := O + (e[0] as Vector3)
	o.y = O.y + e[0].y - 100.0 if e[0].y > 50.0 else maxf(Land.height(o.x, o.z), 0.0) + e[0].y
	main.cam.look_at_from_position(o, O + e[1])
	for i in 40: await get_tree().process_frame
	var s := {"gpu": 0.0, "cpu": 0.0, "calls": 0}
	var n := 150
	for i in n:
		await get_tree().process_frame
		s.gpu += RenderingServer.viewport_get_measured_render_time_gpu(id) / n
		s.cpu += RenderingServer.viewport_get_measured_render_time_cpu(id) / n
	s.calls = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	main.free_eye = false
	return s

# ---- how high a floor's edge he walks up onto:  part=step

func _step() -> void:
	for k: String in ["floor", "found", "floorP"]:
		var told_ := []
		for up: float in [0.1, 0.2, 0.25, 0.3, 0.34, 0.38, 0.42, 0.46, 0.5]:
			Build.clear()
			flat(0.0, 10.0, up)
			for x: int in [-1, 1]: for z: int in [-1, 1]: Build.place(k, O.x + x, O.y, O.z + z, 0.0)
			await tp(O.x + 0.4, O.z + 6.0, O.x + 0.4, O.z)
			await _leg(O.x + 0.4, O.z + 0.3)
			var on_: bool = dist(O.x + 0.4, O.z + 0.3) < 0.7
			var q := Things.walls_near(h().p.x, h().p.z).filter(func(w: Variant) -> bool: return absf(w[1] - h().p.z) < 1.0 or absf(w[3] - h().p.z) < 1.0).map(func(w: Variant) -> String: return "%.2f to %.2f" % [w[6] - h().p.y, w[5] - h().p.y])
			told_.append("%.2f %s" % [up, "up" if on_ else "STOPPED at %.2f from its edge, walls %s" % [h().p.z - O.z - 2.0, q]])
		say("   %s: %s" % [k, "; ".join(told_)])
	var told2 := []
	for up: float in [0.0, 0.1, 0.2, 0.26, 0.28, 0.30, 0.31, 0.32]:      # a stair up to a floor whose house stands so high over the ground: its foot hangs there
		Build.clear()
		flat(0.0, 10.0, up)
		for x: int in [-1, 1]: for z: int in [-2, 2]: Build.place("post", O.x + x, O.y, O.z - 3.0 + z * 0.5, 0.0)
		for x: int in [-1, 1]: Build.place("floor", O.x + x, O.y + W, O.z - 3.0, 0.0)
		var s := Build.place("stair", O.x + 0.4, O.y, O.z - 0.8, 0.0)
		await tp(O.x + 0.4, O.z + 3.5, O.x + 0.4, O.z)
		await _leg(O.x + 0.4, O.z - 2.6)
		told2.append("%.2f (its first tread %.2f over him) %s" % [up, (O.y + (s.K.dy0 if s else 0.0)) - Land.height(O.x + 0.4, O.z + 0.5), "no stair" if s == null else "up" if h().p.y > O.y + 2.0 else "STOPPED at its foot"])
	say("   stair, its foot over the ground: %s" % "; ".join(told2))

# ---- posts set by looking under a roof that is there already, a low one and a lean-to's:  part=post out=C:/folder

func _post() -> void:
	for deck: bool in [false, true]:
		Build.clear()
		rows = []
		flat()
		floors("floor", -2, 2, -2, 2)
		room("wall", -2, 2, -2, 2, {Vector2i(1, 2): "door"})
		roof_z("roofL", -2, 2, -2, 2, W)
		if deck: floors("floor", 2, 4, -2, 2)
		for z: int in [-1, 1]: P("roofL", 3, W - 1, z, H)
		stand_all()
		rows = []
		for k: String in ["post", "postS"]:
			main.building(true, k)
			Builder.choose(k)
			for z: int in [-2, 0, 2]:
				var foot := Vector3(O.x + 4.0, ground(4, z) + O.y, O.z + z)
				h().place(foot + Vector3(3.6, 0, 1.4), 0.0)
				h().p.y = Land.height(h().p.x, h().p.z)
				main.view.y = NAN
				await _see(foot + Vector3(0, 0.7, 0))
				var g := Builder.ghost
				if g == null: say("   %s at z %d: no place" % [k, z])
				else: say("   %s at z %d under a lean-to%s: offered %.2f from where he looks, its foot %.2f over what is under it, its head %.2f over the roof's foot, state %s" % [k, z, " with a floor" if deck else "", Vector2(g.x - foot.x, g.z - foot.z).length(), g.y - Build.floor_at(g.x - 0.1, g.z, g.y + 0.5), g.y + (2.8 if k == "post" else 1.4) - (O.y + W - 1), Builder.state])
				click()
				await step(8)
				h().place(O + Vector3(0, 0, 30), 0.0)
			main.building(false)
			main.hud.visible = false
			main.free_eye = true
			main.cam.look_at_from_position(O + Vector3(7.5, 1.3, 5.0), O + Vector3(3, 0.9, 0))
			await step(20)
			await pic("posts_%s_%s" % [k, "deck" if deck else "ground"])
			main.free_eye = false
			for p: Build.Piece in Build.parts.filter(func(q: Build.Piece) -> bool: return q.K.fam == "P"): Build._drop(p)

func _see(to: Vector3) -> void:
	for i in 40:
		await step()
		var c: Vector3 = main.cam.global_position
		var d: Vector3 = -main.cam.global_basis.z
		var w := (to - c).normalized()
		main.view.yaw += wrapf(atan2(w.x, w.z) - atan2(d.x, d.z), -PI, PI) * 0.8
		main.view.pitch = clampf(main.view.pitch - (asin(w.y) - asin(d.y)) * 0.8, -1.05, 1.45)
	await step(3)

# ---- how high a short post is drawn whose foot is on the floor under a roof 1.8 over it:  part=gap

func _gap() -> void:
	var bad := []
	var n := 0
	for i in 60:
		Build.clear()
		rows = []
		flat(0.0, 10.0, 0.25 + i * 0.05)
		floors("floorP", -2, 4, -2, 2)
		room("wall", -2, 2, -2, 2, {Vector2i(1, 2): "door"})
		roof_z("roofL", -2, 2, -2, 2, W)
		for z: int in [-1, 1]: P("roofL", 3, W - 1, z, H)
		posts([[4, 0]], 0.0, "postS")
		stand_all()
		for p in Build.parts: if p.k == "postS":
			n += 1
			if p.mesh.get_aabb().end.y < 1.6: bad.append("floor at %.2f: %.2f" % [O.y, p.mesh.get_aabb().end.y])
			if bad.size() == 1 and p.mesh.get_aabb().end.y < 1.6:
				main.hud.visible = false
				main.free_eye = true
				main.cam.look_at_from_position(O + Vector3(7.0, 1.3, 4.5), O + Vector3(3.6, 1.2, 0))
				await step(20)
				await pic("gap")
	say("   short posts under a roof 1.8 over the floor: %d of %d end below it: %s" % [bad.size(), n, bad.slice(0, 8)])

# ---- how often a stair whose foot hangs over the ground stops him at a run, from forty starts:  part=foot      and when it goes down into the ground:  part=foot sunk=1

func _foot() -> void:
	for sprint: bool in [false, true]:
		var told_ := []
		for up: float in ([-0.2, -0.4, -0.6, -0.9, -1.2, -1.6] if main.args.has("sunk") else [0.0, 0.15, 0.2, 0.25, 0.3, 0.32]):
			Build.clear()
			flat(0.0, 10.0, up)
			for x: int in [-1, 1]: for z: int in [-1, 1]: Build.place("post", O.x + x, O.y, O.z - 3.0 + z, 0.0)
			for x: int in [-1, 1]: Build.place("floor", O.x + x, O.y + W, O.z - 3.0, 0.0)
			if Build.place("stair", O.x + 0.4, O.y, O.z - 0.8, 0.0) == null: continue
			var held := 0
			for i in 40:
				h().place(Vector3(O.x + 0.4, Land.height(O.x + 0.4, O.z + 3.0 + i * 0.013), O.z + 3.0 + i * 0.013), PI)
				await step(4)
				if sprint: key(KEY_SHIFT)
				key(KEY_W)
				for n in 45:
					look(O.x + 0.4, O.z - 3.0)
					await step()
				key(KEY_W, false)
				if sprint: key(KEY_SHIFT, false)
				await step(2)
				if h().p.y < (O.y + 0.6 if up >= 0.0 else O.y + W - 0.5): held += 1
			told_.append("%.2f over the ground: %d of 40" % [up, held])
		say("   stopped at the foot of a stair, %s: %s" % ["sprinting" if sprint else "running", "; ".join(told_)])

# ---- what stands up through a lean-to's roof, 1.8 at its foot: walls of each kind under its edge and at its end, posts that were there before it:  part=low out=C:/folder

func _low() -> void:
	for first: bool in [true, false]:      # what stands there, then the roof; and the roof first
		for k: String in ["wall", "daub", "logs", "logBig", "elmW", "stoneT", "half", "window", "door", "post", "rail"]:
			Build.clear()
			rows = []
			flat()
			floors("floor", -2, 4, -2, 2)
			room("wall", -2, 2, -2, 2, {Vector2i(1, 2): "door"})
			roof_z("roof", -2, 2, -2, 2, W)
			var them := []
			if k == "post": them = [[4, 0, 0.0], [4, 2, 0.0]]
			elif k == "rail": them = [[4, 1, H], [3, 2, 0.0]]
			else: them = [[4, 1, H], [3, 2, 0.0]]
			if not first: for z: int in [-1, 1]: P("roofL", 3, W - 1, z, H)
			for t: Array in them: P(k, t[0], 0, t[1], t[2])
			if first: for z: int in [-1, 1]: P("roofL", 3, W - 1, z, H)
			stand_all()
			var over := []
			for p in Build.parts:
				if p.k != k or p.at.x < O.x + 2.5: continue
				var up: float = p.mesh.get_aabb().end.y      # its top at its outer end, over the roof there: a wall's cut says it, a post's shape
				if p.K.fam == "W":
					var its: float = p.K.s[2].y
					var end := signf((p.inv * (O + Vector3(4, 0, t_of(p).z))).x) if absf(sin(p.a)) < 0.5 else 0.0
					up = minf(its, p.K.cut.high(end)) if p.K.cut else its
				over.append("%.2f" % (up - (W - 1)))
			say("   %s, %s: its top %s over the roof's foot (under its edge, at its end)" % [k, "there before the roof" if first else "laid under the roof", ", ".join(over)])
			if first and k in ["window", "post"]:
				main.hud.visible = false
				main.free_eye = true
				main.cam.look_at_from_position(O + Vector3(8.0, 2.6, 5.5), O + Vector3(3, 1.4, 0))
				await step(20)
				await pic("low_%s" % k)
				main.free_eye = false
			if not first and k in ["window", "door"]:
				for p: Build.Piece in Build.parts.filter(func(r: Build.Piece) -> bool: return r.k == k and r.at.x > O.x + 2.5): Build._drop(p)
				main.building(true, k)
				Builder.choose(k)
				for t: Array in them:
					h().place(O + Vector3(7.0, 0, 5.0), 0.0)
					h().p.y = Land.height(h().p.x, h().p.z)
					main.view.y = NAN
					await _see(O + Vector3(t[0], 0.3, t[1]))
					var g := Builder.ghost
					say("      in his hand at %s: %s" % [Vector2(t[0], t[1]), "no place" if g == null else "offered %.2f off, %s %s" % [Vector2(g.x - O.x - t[0], g.z - O.z - t[1]).length(), Builder.state, Builder.why]])
				main.building(false)

func t_of(p: Build.Piece) -> Vector3: return p.at - O

# ---- how high stone can be built, and with what within it:  part=stone

func _stone() -> void:
	for how: String in ["stone alone", "posts within the wall", "on a post at its middle"]:
		Build.clear()
		flat()
		var n := 0
		for i in 9:
			if how == "posts within the wall": Build.place("post", O.x - 1.0, O.y + W * i, O.z, 0.0)
			var p := Build.place("stoneT", O.x, O.y + W * i, O.z, 0.0)
			if how == "on a post at its middle": Build.place("post", O.x, O.y + W * i, O.z, 0.0)
			if p == null: break
			n += 1
		say("   %s: %d storeys" % [how, n])
	for deck: String in ["floor", "found"]:
		Build.clear()
		flat()
		for i in 2: Build.place("stoneT", O.x, O.y + W * i, O.z, 0.0)
		var f := Build.place(deck, O.x, O.y + W * 2, O.z - 1.0, 0.0)
		say("   %s on two storeys of stone: held %.0f" % [deck, f.h if f else 0.0])
