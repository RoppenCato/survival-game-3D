extends "res://tests/beasts_moves.gd"
## How dead beasts lie, and how they came to: whether their legs are legs. Read off the bones as they are drawn, not off the joints that carry them, so that it holds for any way of falling.
##   sh tools/run.sh bot=carcass out=C:/folder [only=falls,ends,look,film,carry] [kinds=wolf,deer] [n=3: so many rounds of the twelve ways] [say=1: every fall by itself]
## `falls`: each kind struck dead in twelve ways (standing and running, from four sides, on the flat and on a slope); `look`: how they lie, from above; `film`: along the fall;
## `carry`: how much hooves, nose and tail stir against his shoulders while he stands with it, and in each step as he goes (in the world: water=north for the reindeer's own land).

const ALL := ["wolf", "deer", "reindeer", "boar", "bear"]
const LEGS := ["fL", "fR", "hL", "hR"]
## What the joints of a four-legged beast do, in degrees, wider than any of its movements: [up fore, elbow or knee, wrist or hock] (forward is over 0), how far a leg goes out and in, how far the shank leaves the leg's plane.
const BENDS := {"f": [Vector2(-100, 80), Vector2(-6, 150), Vector2(-150, 45)], "h": [Vector2(-65, 110), Vector2(-150, -3), Vector2(-40, 110)]}
const ASIDE := 48.0
const ASKEW := 32.0
const TWIST := 35.0               ## chest against haunches
const FAST := 8.0                 ## metres a second, a hoof against its own shoulder, after the first tenth of a second: a running leg swings as it ran

var tilt := 0.0
var towards := Vector2(1, 0)
func level(x: float, z: float) -> float: return Y + ((x - 150.0) * towards.x + z * towards.y) * tilt

func _kind(k: String) -> Dictionary: return Beasts.KIND["deer" if k == "reindeer" else k]

func rot(f: Fig, n: String) -> Quaternion:
	return (f.bone(n).basis.orthonormalized().get_rotation_quaternion() * f.S.whole[f.S.at[n]].basis.get_rotation_quaternion().inverse()).normalized()

## [up fore, bend, foot, out, askew] in degrees
func angles(f: Fig, l: String) -> Array:
	var R := rot(f, "chest" if l[0] == "f" else "hips").inverse()
	var a := f.bone(l + "_up").origin
	var b := f.bone(l + "_lo").origin
	var c := f.bone(l + "_ft").origin
	var u := (R * (b - a)).normalized()
	var w := (R * (c - b)).normalized()
	var t := R * (rot(f, l + "_ft") * Vector3.DOWN)
	var x := (Vector3.RIGHT - u * u.x).normalized()
	var fore := u.cross(x)
	var x2 := (x - w * w.dot(x)).normalized()
	var fore2 := w.cross(x2)
	return [rad_to_deg(atan2(u.z, -u.y)), rad_to_deg(atan2(w.dot(fore), w.dot(u))), rad_to_deg(atan2(t.dot(fore2), t.dot(w))), rad_to_deg(asin(clampf(u.x, -1, 1))) * (1.0 if l[1] == "L" else -1.0), rad_to_deg(asin(clampf(w.dot(x), -1, 1)))]

func hoof(f: Fig, l: String) -> Vector3:
	if f.S.at.has(l + "_to"): return f.bone(l + "_to").origin
	var i: int = f.S.at[l + "_ft"]
	return f.bone(l + "_ft").origin + rot(f, l + "_ft") * Vector3(0, -(f.S.whole[i].origin.y - 0.03) * f.size, 0)

func bad(f: Fig, l: String) -> String:
	var g := angles(f, l)
	var B: Array = BENDS[l[0]]
	for i in 3:
		if g[i] < B[i].x or g[i] > B[i].y: return "%s %s %d" % [l, ["up", "knee", "foot"][i], g[i]]
	if absf(g[3]) > ASIDE: return "%s aside %d" % [l, g[3]]
	if absf(g[4]) > ASKEW: return "%s askew %d" % [l, g[4]]
	return ""

## How its skin meets the ground: how far under it the lowest hundredth of the trunk's skin is, and how much of its length has skin within 3 cm of it (chest to rump, in tenths).
func skin(f: Fig) -> Array:
	var low := []
	var near := {}
	for n: String in f.parts:
		var m: MeshInstance3D = f.parts[n]
		var T := []
		for i in m.skin.get_bind_count():
			var b := m.skin.get_bind_bone(i)
			T.append((f.global_transform * f.sk.get_bone_global_pose(b)) * m.skin.get_bind_pose(i))
		var trunk := ["body", "chest", "hips"].map(func(q: String) -> int: return f.S.at[q])
		for s in m.mesh.get_surface_count():
			var A: Array = m.mesh.surface_get_arrays(s)
			var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
			var Bn: PackedInt32Array = A[Mesh.ARRAY_BONES]
			var Wt: PackedFloat32Array = A[Mesh.ARRAY_WEIGHTS]
			var per := Bn.size() / V.size()
			for i in range(0, V.size(), 3):
				var at := Vector3.ZERO
				var most := 0
				for j in per:
					if Wt[i * per + j] > Wt[i * per + most]: most = j
				if not m.skin.get_bind_bone(Bn[i * per + most]) in trunk: continue
				for j in per: at += (T[Bn[i * per + j]] as Transform3D) * V[i] * Wt[i * per + j]
				low.append(high(at))
				if high(at) < 0.03: near[int(V[i].z * 10.0)] = true
	low.sort()
	return [low[low.size() / 100], near.size()]

func high(q: Vector3) -> float: return q.y - level(q.x, q.z)

const BLOWS := [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]      ## to its left, its right, from behind, from before

## One struck dead: way 0 to 11. Gives back the one that falls; `falls` steps it.
func struck_down(k: String, way: int, at: Vector3) -> Foe:
	tilt = 0.0 if way < 8 else 0.32
	towards = [Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1)][way % 4]
	var n := _one(k, at)
	n.st = "close"
	n.v = 0.0 if way < 4 or way > 9 else (_kind(k).run as float) * 0.75
	n.p.z -= n.v * 0.8
	for i in 40 + way * 3 + randi() % 12:
		show(n, S)
		n.p.y = level(n.p.x, n.p.z)
	var u: Vector3 = (BLOWS[way % 4] as Vector3).rotated(Vector3.UP, (randf() - 0.5) * 0.9)
	var hard := 0.6 + randf() * 1.1
	n.alive = false
	n.st = "dead"
	n.push = Vector3(0, 0, n.v * 0.8) + u * 1.2 * hard
	n.one = {"n": "death", "t": 0.0, "d": 0.75}
	n._fall(n.p - u, hard)
	n.v = 0.0
	return n

## A reindeer is a deer of the north (Beasts._reindeer).
func _one(k: String, at: Vector3) -> Foe:
	if k != "reindeer": return one(k, at, 0.0)
	var n := one("deer", at, 0.0)
	n.fig.queue_free()
	n.fig = Fig.beast("reindeer")
	n.add_child(n.fig)
	return n

func follow(n: Foe) -> void:
	n._dt = S
	if n.fig.fall: n.p = Vector3(n.fig.fall.place().x, level(n.fig.fall.place().x, n.fig.fall.place().z), n.fig.fall.place().z)
	n._show_beast(S)

func _falls(k: String) -> void:
	var rounds := int(main.args.get("n", "3"))
	var tells: bool = main.args.has("say")
	var all := 0
	var c := {"bent wrong in the fall": 0, "bent wrong at rest": 0, "foot over its shoulder": 0, "foot behind its back": 0, "twisted back": 0, "whipping leg": 0, "leg into the ground": 0, "on its back": 0, "on its end": 0, "head up": 0}
	var twist := []
	var worst := []
	var fast := []
	var flaps := []
	var pair := []
	var wrong := []
	var late := []
	var breast := 0
	var skins := []
	var lens_ := []
	var times := 0
	for r in rounds:
		for way in 12:
			var n := struck_down(k, way, Vector3(150, Y, 0))
			var f := n.fig
			all += 1
			var in_fall := 0
			var what := ""
			var top := 0.0
			var top_at := 0.0
			var was := {}
			var knee := {}
			var turned := {}
			var flap := 0
			var most := 0.0
			var deep := 0.0
			var t := 0.0
			while t < 6.0 and not (f.fall and f.fall.asleep):
				follow(n)
				t += S
				var u0 := Time.get_ticks_usec()
				for l: String in LEGS:
					var e := bad(f, l)
					if e != "":
						in_fall += 1
						what = e
					var mid := "chest" if l[0] == "f" else "hips"
					var h := rot(f, mid).inverse() * (hoof(f, l) - f.bone(l + "_up").origin)
					if was.has(l):
						var v: float = h.distance_to(was[l]) / S
						if v > top and t > 0.1:
							top_at = t
							top = v
					was[l] = h
					deep = maxf(deep, -high(hoof(f, l)))
					var g: float = angles(f, l)[1]
					if not knee.has(l): knee[l] = [g, 0.0]
					var K: Array = knee[l]      # a turn back of more than twelve degrees
					if K[1] == 0.0 and absf(g - K[0]) > 12.0: K[1] = signf(g - K[0])
					if K[1] != 0.0:
						if (g - K[0]) * K[1] > 0.0: K[0] = g
						elif absf(g - K[0]) > 12.0:
							flap += 1
							K[1] = -K[1]
							K[0] = g
				times += 1
			late.append(t)
			if tells and t > 3.5:
				var F := f.fall
				var L := range(F.p.size())
				L.sort_custom(func(a: int, b: int) -> bool: return F.p[a].distance_to(F.o[a]) > F.p[b].distance_to(F.o[b]))
				print("   %s %d.%d still after %.1f: %s" % [k, r, way, t, ", ".join(L.slice(0, 5).map(func(a: int) -> String: return "%s %.2f" % [F.W.P[a][0], F.p[a].distance_to(F.o[a]) * 120.0]))])
			fast.append(top)
			flaps.append(flap)
			wrong.append(in_fall)
			var said := []
			if in_fall > 4 * 3: 
				c["bent wrong in the fall"] += 1
				said.append("in the fall %d (%s)" % [in_fall, what])
			if top > FAST:
				c["whipping leg"] += 1
				said.append("%.1f m/s at %.2f" % [top, top_at])
			if deep > 0.10:
				c["leg into the ground"] += 1
				said.append("%.2f into the ground" % deep)
			var chest := rot(f, "chest")
			var hips := rot(f, "hips")
			var tw := rad_to_deg(chest.angle_to(hips))
			twist.append(tw)
			if tw > TWIST:
				c["twisted back"] += 1
				said.append("twisted %d" % tw)
			var up := (chest * Vector3.UP).y
			if up < -0.55:
				c["on its back"] += 1
				said.append("on its back")
			if up > 0.5: breast += 1
			var end := absf((f.bone("chest").origin - f.bone("hips").origin).normalized().y)      # the slopes here are one in three at the most
			if end > 0.5:
				c["on its end"] += 1
				said.append("on its end, %.2f, still after %.1f" % [end, t])
			var e := ""
			for l: String in LEGS:
				if bad(f, l) != "": e = bad(f, l)
			if e != "":
				c["bent wrong at rest"] += 1
				said.append("at rest " + e)
			for two: Array in [["fL", "fR", "chest"], ["hL", "hR", "hips"]]:
				var roof := maxf(high(f.bone(two[0] + "_up").origin), high(f.bone(two[1] + "_up").origin))
				var o := false
				var bk := false
				for l: String in [two[0], two[1]]:
					if high(hoof(f, l)) > roof + 0.03 or high(f.bone(l + "_ft").origin) > roof + 0.05: o = true
					if (rot(f, two[2]).inverse() * (hoof(f, l) - f.bone(two[2]).origin)).y > 0.0: bk = true
				if o:
					c["foot over its shoulder"] += 1
					said.append(two[0] + " over its shoulder")
				if bk:
					c["foot behind its back"] += 1
					said.append(two[0] + " behind its back")
				pair.append(hoof(f, two[0]).distance_to(hoof(f, two[1])))
			if high(f.bone("head").origin) > 0.35 * _kind(k).tall:
				c["head up"] += 1
				said.append("head %.2f up" % high(f.bone("head").origin))
			skins.append(skin(f)[0])
			lens_.append(skin(f)[1])
			if tells and said: print("   %s %d.%d: %s" % [k, r, way, ", ".join(said)])
			n.queue_free()
		await get_tree().process_frame
	for L: Array in [twist, fast, pair, flaps, wrong, late, skins, lens_]: L.sort()
	var one_in := func(L: Array, u: float) -> float: return L[int((L.size() - 1) * u)]
	print("CARCASS %s, %d falls, faults: %s" % [k, all, ", ".join(c.keys().map(func(q: String) -> String: return "%s %d" % [q, c[q]]))])
	print("CARCASS %s: the lowest hundredth of the trunk's skin %.3f m over the ground in the middle, %.3f to %.3f; on the ground for %d tenths of a metre, %d at the least" % [k, one_in.call(skins, 0.5), skins[0], skins[-1], one_in.call(lens_, 0.5), lens_[0]])
	print("CARCASS %s: chest against haunches %d degrees in the middle, %d in one of ten, %d at the most; a hoof %.1f m/s in the middle, %.1f in one of ten, %.1f at the most; a knee turns back %d times in the middle, %d in one of ten; a pair of hooves %.2f m apart, %.2f in one of ten; %d on the breast; still after %.1f s, %.1f at the latest; frames of a leg bent wrong: %d in the middle, %d in one of ten" % [k,
		one_in.call(twist, 0.5), one_in.call(twist, 0.9), twist[-1], one_in.call(fast, 0.5), one_in.call(fast, 0.9), fast[-1], one_in.call(flaps, 0.5), one_in.call(flaps, 0.9), one_in.call(pair, 0.5), one_in.call(pair, 0.9), breast, one_in.call(late, 0.5), late[-1], one_in.call(wrong, 0.5), one_in.call(wrong, 0.9)])

func play() -> void:
	var h: Hero = main.hero
	var kinds: Array = Array(str(main.args.get("kinds", ",".join(ALL))).split(","))
	if on("falls") or on("ends") or on("look") or on("film"):
		var mid := Vector3(150, Y, 0)
		var gear := main.hud.visible
		Paws.stage = level
		Sky3.to(11.0)
		main.hud.visible = false
		h.fixed = {"x": mid.x + 9.0, "y": Y, "z": mid.z + 3.0, "yaw": -1.57, "clip": "idle"}
		Fig.look_from(Transform3D(Basis(Vector3.UP, PI * 0.5), mid + Vector3(6.0, 1.6, 0)))
		if on("falls"): for k: String in kinds: await _falls(k)
		if on("ends"): for k: String in kinds: await _ends(k)
		if on("look") or on("film"):
			stage(mid, 40.0)
			if on("look"): for k: String in kinds: await _look(k)
			if on("film"): for k: String in kinds: await _film(k)
		Paws.stage = Callable()
		h.fixed = null
		main.hud.visible = gear
	if main.args.has("only") and on("carry"): await _carry(kinds)
	if main.args.has("only") and on("worn"): await _worn(kinds)

## Set dead upright, on its rump and on its nose, without speed: none may stay so. (In a sheet of eight bears one stood there like a barrel; no count of falls had come upon it.)
func _ends(k: String) -> void:
	var stood := 0
	for i in 24:
		seed(500 + i)
		var n := struck_down(k, i % 4, Vector3(150, Y, 0))
		var F := n.fig.fall
		F.t = 0.5
		F._prop = []
		F._q = (Quaternion(Vector3.UP, i * 0.7) * Quaternion(Vector3.RIGHT, (-PI if i % 2 == 0 else PI) * 0.5 + (i % 3) * 0.04)).normalized()
		F._c = Vector3(150, Y + 1.2 * _kind(k).tall, 0)
		F._v = Vector3.ZERO
		F._w = Vector3.ZERO
		F._place()
		for j in 420:
			follow(n)
			if F.asleep: break
		if absf((n.fig.bone("chest").origin - n.fig.bone("hips").origin).normalized().y) > 0.5: stood += 1
		n.queue_free()
	await get_tree().process_frame
	want(stood == 0, "%s: %d of 24 set upright stay so" % [k, stood])

## Twelve of a kind as they lie, straight from above and from the player's eye.
func _look(k: String) -> void:
	var big: float = maxf(0.7, _kind(k).tall)
	for view: Array in [["above", 0.02, 9.0], ["eye", 4.2, 2.6]]:
		seed(int(main.args.get("seed", "7")))
		var sheet: Image
		for way in 8:
			var n := struck_down(k, way, Vector3(150, Y, 0))
			for i in 400:
				follow(n)
				if n.fig.fall.asleep: break
			for i in 20: follow(n)
			var at := n.fig.fall.place()
			mark = func(): return [Vector3(at.x, Y, at.z), 0.4 + way * 1.3 if view[0] == "eye" else 0.0]
			eye = [0.0, view[1], view[2], 0.1]
			lens = 16.0 * big if view[0] == "above" else 32.0 * big
			var m := await picture()
			var s := mini(m.get_height(), m.get_width())
			m = m.get_region(Rect2i((m.get_width() - s) / 2, 0, s, s))
			m.resize(cell * 2, cell * 2, Image.INTERPOLATE_LANCZOS)
			if sheet == null: sheet = Image.create_empty(cell * 8, cell * 4, false, m.get_format())
			sheet.blit_rect(m, Rect2i(0, 0, cell * 2, cell * 2), Vector2i(way % 4 * cell * 2, way / 4 * cell * 2))
			n.queue_free()
		sheet.save_png("%s/look_%s_%s.png" % [out, k, view[0]])

func _film(k: String) -> void:
	var big: float = maxf(0.7, _kind(k).tall)
	for way in [0, 3, 5, 7] if not main.args.has("way") else [int(main.args.way)]:
		seed(int(main.args.get("seed", "7")) + way)
		var n := struck_down(k, way, Vector3(150, Y, 0))
		eye = [1.57, 6.0, 2.4, 0.25]
		lens = 24.0 * big
		var sheet: Image
		for i in 15:
			var at: Vector3 = n.fig.fall.place()
			mark = func(): return [Vector3(at.x, Y, at.z), 0.0]
			var m := await picture()
			var s := mini(m.get_height(), m.get_width())
			m = m.get_region(Rect2i((m.get_width() - s) / 2, 0, s, s))
			m.resize(600, 600, Image.INTERPOLATE_LANCZOS)
			if sheet == null: sheet = Image.create_empty(3000, 1800, false, m.get_format())
			sheet.blit_rect(m, Rect2i(0, 0, 600, 600), Vector2i(i % 5 * 600, i / 5 * 600))
			for j in 4 if i < 10 else 10: follow(n)
		sheet.save_png("%s/film_%s_%d.png" % [out, k, way])
		n.queue_free()

## Him with it on his shoulders: standing, from four sides (the last from behind, as the player sees him), and eight moments of a run.
func _worn(kinds: Array) -> void:
	var he: Hero = main.hero
	main.hud.visible = false
	he.fixed = null
	he.one = {}
	main.free_eye = false
	Sky3.to(11.0)
	ticks(5)
	for k: String in kinds:
		if not Borne.HOW.has(k): continue
		seed(int(main.args.get("seed", "7")))
		he.place(Vector3(60.0, Land.height(60.0, 4.0), 4.0), -1.4)
		main.view.yaw = -1.4
		var n := Beasts.make(k, 60.0 + sin(-1.4) * 1.1, 4.0 + cos(-1.4) * 1.1, {"once": true, "yaw": 0.4})
		ticks(3)
		n.hurt(999.0, he.p, 0.5)
		ticks(300)
		Fight.take_up(n)
		ticks(240)
		var sheet: Image
		for i in 12:
			if i == 4:
				hold("w", 1.0)
				ticks(90)
			if i > 4: ticks(5)
			mark = func(): return [Vector3(he.p.x, he.drawn, he.p.z), he.yaw]
			eye = [[0.5, 1.57, -0.6, 3.14, 0.6, 0.6, 0.6, 0.6, 2.6, 2.6, 2.6, 2.6][i], 3.6, 1.7, 1.15]
			lens = 36.0
			main.free_eye = true
			var m := await picture()
			main.free_eye = false
			var s := mini(m.get_height(), m.get_width())
			m = m.get_region(Rect2i((m.get_width() - s) / 2, 0, s, s))
			m.resize(800, 800, Image.INTERPOLATE_LANCZOS)
			if sheet == null: sheet = Image.create_empty(3200, 2400, false, m.get_format())
			sheet.blit_rect(m, Rect2i(0, 0, 800, 800), Vector2i(i % 4 * 800, i / 4 * 800))
		sheet.save_png("%s/worn_%s.png" % [out, k])
		hold("w", 0.0)
		Fight.set_down()
		ticks(20)
		Beasts.gone(n)
		ticks(5)

## So many seconds at so many frames a second, and with uneven=1 no two alike, as on a real computer.
func _uneven(secs: float, hz: float, each: Callable) -> void:
	var t_ := 0.0
	while t_ < secs:
		var dt := 1.0 / hz * (0.6 + 0.8 * randf() if main.args.has("uneven") else 1.0)
		t_ += dt
		main.step(dt)
		if each.is_valid(): each.call(dt)

func _carry(kinds: Array) -> void:
	var hz := float(main.args.get("hz", "60"))
	var he: Hero = main.hero
	main.hud.visible = false
	he.fixed = null
	he.one = {}
	main.free_eye = false
	Sky3.to(11.0)
	ticks(5)
	var spot := Vector3(60.0, 0, 4.0)
	if main.args.has("at"): spot = Vector3(float(str(main.args.at).split(",")[0]), 0, float(str(main.args.at).split(",")[1]))
	for k: String in kinds:
		if not Borne.HOW.has(k): continue
		for r in int(main.args.get("n", "3")):
			he.place(Vector3(spot.x, Land.height(spot.x, spot.z), spot.z), -1.4)
			main.view.yaw = -1.4
			main.view.pitch = 0.18
			main.view.want = 4.2
			var x := spot.x + sin(-1.4) * 1.1
			var z := spot.z + cos(-1.4) * 1.1
			var n := Beasts.make(k, x, z, {"once": true, "yaw": r * 2.1})
			ticks(3)
			n.hurt(999.0, he.p, 0.5)
			ticks(300)
			Fight.take_up(n)
			ticks(90)
			var L: Array = LEGS.map(func(l: String) -> Callable: return func() -> Vector3: return hoof(n.fig, l))
			L.append(func() -> Vector3: return n.fig.bone("head") * Vector3(0, 0, 0.2))
			L.append(func() -> Vector3: return n.fig.bone("tail") * Vector3(0, 0.2, 0))
			for part: Array in [["first second", 1.0, 0.0], ["standing", 5.0, 0.0], ["going", 4.0, 1.0], ["stopping", 1.0, 0.0], ["after it", 4.0, 0.0]]:
				hold("w", part[2])
				if part[0] == "going": _uneven(1.0, hz, Callable())
				# against his own place and way, against his shoulders as they are and turn, and against the place between them alone: how far each goes in all, how fast, and the worst jump of its speed from one frame to the next
				var far_ := [0.0]
				var seen := {"him": [], "shoulders": [], "nape": []}
				for w: String in seen: for j in L.size(): seen[w].append({"lo": Vector3.ONE * 1e9, "hi": Vector3.ONE * -1e9, "at": null, "v": null, "fast": 0.0, "jump": 0.0})
				_uneven(part[1], hz, func(dt: float) -> void:
					var l := he.fig.bone("LeftArm").origin
					var r_ := he.fig.bone("RightArm").origin
					var x_ := (l - r_).normalized()
					var up := (Vector3.UP - x_ * x_.y).normalized()
					var from := {"him": Transform3D(Basis(Vector3.UP, he.yaw), Vector3(he.p.x, he.drawn, he.p.z)).affine_inverse(), "shoulders": Transform3D(Basis(x_, up, x_.cross(up)), (l + r_) * 0.5).affine_inverse(),
						"nape": Transform3D(Basis(Vector3.UP, he.yaw), (l + r_) * 0.5).affine_inverse()}
					for Lg: Dictionary in n.fig.fall.on_him._legs.values():
						if Lg.in != "": far_[0] = maxf(far_[0], (n.fig.fall.p[Lg.lo].lerp(n.fig.fall.p[Lg.ft], Lg.at)).distance_to(he.fig.place(Lg.in).global_position))
					for w: String in seen: for j in L.size():
						var o_: Dictionary = seen[w][j]
						var q: Vector3 = (from[w] as Transform3D) * (L[j] as Callable).call()
						o_.lo = (o_.lo as Vector3).min(q)
						o_.hi = (o_.hi as Vector3).max(q)
						if o_.at != null:
							var v: Vector3 = (q - (o_.at as Vector3)) / dt
							o_.fast = maxf(o_.fast, v.length())
							if o_.v != null: o_.jump = maxf(o_.jump, (v - (o_.v as Vector3)).length())
							o_.v = v
						o_.at = q)
				for w: String in seen:
					var far: Array = seen[w].map(func(q: Dictionary) -> float: return ((q.hi as Vector3) - (q.lo as Vector3)).length() * 100.0)
					print("CARRY %s %d %-12s against %-9s: hooves %.1f %.1f %.1f %.1f cm, nose %.1f, tail %.1f; fastest %.2f m/s, worst jump of speed %.2f; fist from shank %.1f" % [k, r, part[0], w, far[0], far[1], far[2], far[3], far[4], far[5],
						seen[w].map(func(q: Dictionary) -> float: return q.fast).max(), seen[w].map(func(q: Dictionary) -> float: return q.jump).max(), far_[0] * 100.0])
			hold("w", 0.0)
			Fight.set_down()
			ticks(20)
			Beasts.gone(n)
			ticks(5)
		await get_tree().process_frame
