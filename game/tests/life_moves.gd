extends "res://tests/people_moves.gd"
## What people do (src/doings_of.gd), looked at and measured, each part of each doing from before and from the side: six pictures along it, two rows a part.
##   W=640 H=700 sh tools/run.sh bot=life_moves out=C:/folder [only=stir,mow] [parts=taste] [who=0..4] [n=12: so many pictures along each part] [right=1: from his right side] [count=1: numbers alone]
##   things=life_scythe,anvil: those things in rows; far=1: twelve metres off; cost=1: ten at it beside ten who stand; glides=1: what they hold, seen from further off; snaps=1: does a hand snap over; loads=1: what they carry as they go
## Told of each part: how far his hands are from where the work wants them (cm, the most and in the middle), how far his feet slid as they stood, how deep a hand went into his own body.

## Who does it in the picture, and what stands there that his hands are at.
const WHO := {"stir": 3, "spin": 3, "wash": 3, "wring": 3, "hang": 3, "take_in": 3, "comb": 3, "braid": 3, "feed_fire": 3, "mow": 0, "rake": 0, "forge_iron": 4, "bellows": 4, "quench": 4, "sweep": 3, "knead": 3, "scatter": 3, "vat": 3, "pick": 3, "pick_bend": 3, "milk": 3, "stir_low": 3, "gut": 0, "dig": 0, "tar": 0, "wool": 3, "scrub": 3, "dice": 0}
const KIDS := {"swing_legs": 0, "hop": 1, "tug": 1, "peek": 0, "stick": 3, "tag": 1, "flee": 0, "play_ground": 0, "poke_fire": 3}
const PROPS := {"way_snare": [["way_snare", 0, 0, 0.72]], "way_sort": [["way_spread", 0, 0, 0.95]], "stir": [["cauldron", 0, 0, 0.72]], "feed_fire": [["campfire_base", 0, 0, 0.98]], "forge_iron": [["anvil", 0, 0, 0.60]], "quench": [["city_tub_1", 0, 0, 1.28]], "pour": [["trough", 0, 0.04, 0.85]], "look_wares": [["stall_1", 0, 0, 0.98]], "show_wares": [["stall_1", 0, 0, 0.98]],
	"net": [["stool", 0, 0, 0]], "whittle": [["stool", 0, 0, 0]], "comb": [["stool", 0, 0, 0]], "sun": [["bench", 0, 0, 0]], "hang": [["life_line", 0, 0, 0.37]], "take_in": [["life_line", 0, 0, 0.37]], "stack": [["woodpile", 0, -0.24, 0.80]],
	"pour_yoke": [["trough", 0, 0.04, 0.85]], "draw": [["well", 0, 0, 1.10, 1.57]], "grind": [["quern", 0, 0, 0.70, 1.57]], "swing_legs": [["stool", 0, 0, -0.06]], "lean_rail": [["bRail_1", 0, 0.04, 0.42]], "lean_wall": [["bWall_1", 0, 0, -0.42]], "knead": [["elmTable", 0, 0.03, 0.55]], "gut": [["elmTable", 0, 0.03, 0.55]], "vat": [["city_tub_1", 0, 0.14, 1.20]], "tar": [["bWall_1", 0, 0, 0.75]], "eat_bowl": [["stool", 0, 0, 0]], "warm_sit": [["stool", 0, 0, 0], ["campfire_base", 0, 0, 0.95]], "warm": [["campfire_base", 0, 0, 0.95]], "doze": [["bench", 0, 0, 0]], "bench": [["bench", 0, 0, 0]], "milk": [["stool", 0, 0, 0]],
	"lyre": [["stool", 0, 0, 0]], "flute": [["stool", 0, 0, 0]], "tell": [["stool", 0, 0, 0]], "listen": [["stool", 0, 0, 0]], "twine": [["stool", 0, 0, 0]], "wool": [["stool", 0, 0, 0]], "scrub": [["life_tub", 0, 0, 0.62]], "tafl": [["stool", 0, 0, 0], ["stool", 0, 0, 1.10], ["elmTable", 0, 0, 0.55, 0.0, [0.35, 1, 0.55]]], "stir_low": [["campfire_base", 0, 0, 0.72], ["cauldron", 0, -0.17, 0.72]], "poke_fire": [["campfire_base", 0, 0, 1.05]]}
## Who does it with another: how far off that one stands before him, and to his left, and what it does.
const WITH := {"bargain": [1.05, 0.0, "bargain"], "tafl": [1.10, 0.0, "tafl_other"], "glima": [0.86, 0.0, "glima"], "dice": [0.96, 0.0, "dice_other"], "hug": [0.42, 0.0, "hug"], "ball": [3.0, 0.0, "ball"], "whisper": [0.10, 0.50, ""], "shoulder": [0.62, 0.0, ""], "toast": [1.2, 0.0, "toast"], "dance": [0.0, 0.84, "dance"], "tug": [0.40, -0.05, ""], "peek": [0.30, 0.0, ""], "stick": [1.4, 0.0, "stick"]}

var props: Array[Node3D] = []
var far := 0.0
var other: One
var other_o := {}

func play() -> void:
	var h: Hero = main.hero
	var mid := spot(2.0)
	stage(mid)
	h.fixed = {"x": mid.x + 9.0, "y": Y, "z": mid.z + 9.0, "yaw": -1.57, "clip": "idle"}
	mark = func() -> Array: return [mid, 1.57]
	Sky3.to(11.0)
	main.hud.visible = false
	if main.args.has("things"):
		await _things(str(main.args.things).split(","))
		return
	far = float(main.args.get("far", 0)) * 12.0
	if main.args.has("cost"):
		await _cost()
		return
	if main.args.has("snaps"):
		_snaps()
		return
	if main.args.has("joins"):
		_joins()
		return
	if main.args.has("glides"):
		_glides()
		return
	if main.args.has("kids"):
		await _kids()
		return
	if main.args.has("hats"):
		await _hats()
		return
	if main.args.has("loads"):
		for n: String in DoingsOf.CARRY.keys() + Doings.books.reduce(func(a: Array, b: Array) -> Array: return a + b[1].keys(), []) + Ways.LOAD.keys() + ["spin"]: if on(n): await _load(n)
		return
	for n: String in DoingsOf.ALL.keys() + Doings.books.reduce(func(a: Array, b: Array) -> Array: return a + b[0].keys(), []):
		if on(n): await _doing(n)

func _one(look: Dictionary, role_: String, at: Vector3, yaw_: float) -> One:
	var q := One.new()
	q.fig = Fig.person(look)
	q.role = role_
	q.p = at
	q.yaw = yaw_
	main.add_child(q.fig)
	row.append(q)
	return q

func _doing(n: String) -> void:
	var at := spot(2.0)
	var i := int(main.args.get("who", WHO.get(n, 2)))
	var q := _one(LOOKS[i] if not KIDS.has(n) else KID[KIDS[n]], ["farmer", "smith", "merchant", "weaver", "farmer"][i], at, 1.57)
	for a: Array in PROPS.get(n, []):
		var t := Fig.thing(a[0])
		if t == null: continue
		t.position = at + Basis(Vector3.UP, 1.57) * Vector3(a[1], a[2], a[3])
		t.rotation.y = 1.57 + (a[4] if a.size() > 4 else 0.0)
		if a.size() > 5: t.scale = Body.v3(a[5])
		main.add_child(t)
		props.append(t)
	var r := Doings.row(n)
	var asked: Array = str(main.args.get("parts", "")).split(",", false)
	var o := {"work": n, "floor": level, "what": main.args.get("what", "basket")}
	if n == "braid":
		other = _one(LOOKS[3], "farmer", at + Vector3(0.42, 0, 0), 1.57)
		other_o = {"sit": true, "floor": level, "rate": 0.5}
	if WITH.has(n):      # the other one
		var w: Array = WITH[n]
		other = _one(LOOKS[0 if i != 0 else 4], "farmer", at + Vector3(w[0], 0, -w[1]), -1.57 if w[0] > 0.3 else 1.57)
		other_o = {"work": w[2], "floor": level, "with": q.fig}
		o["with"] = other.fig
	Man.worker(q, S, main.hero, o)
	var A: Doings.At = Man.of(q.fig).doing
	var parts := []
	if n in ["tag", "flee"]: o.v = 3.0
	for p: Array in r.plan: if not p[0] in parts and (asked.is_empty() and p[0] != "stands" or p[0] in asked): parts.append(p[0])
	_to_part(A, parts[-1])
	_goes(q, o, 40, {})
	var cols := int(main.args.get("n", 6))
	var img: Image
	var W := 0
	var H := 0
	for k in parts.size():
		_to_part(A, parts[k])
		var secs: float = r.parts[parts[k]][0]
		var c := {}
		var each := maxi(1, roundi(secs * 60.0 / A.pace / cols))
		for j in cols:
			if main.args.has("count"):
				_goes(q, o, each, c)
				continue
			_goes(q, o, maxi(1, each / 2), c)
			for side in 2:
				var low: bool = r.has("sits") or KIDS.has(n) or r.get("base", {}).get("h", [0, 0, 0])[1] < -0.3
				eye = [(0.45 if side == 0 else 1.65) * (-1.0 if main.args.has("right") else 1.0), far if far else 2.8 if low else 3.4, 1.15 if low else 1.35, 0.62 if low else 0.90]
				lens = 38.0 if not far else 24.0
				var m := await picture()
				m.resize(m.get_width() / 2, m.get_height() / 2, Image.INTERPOLATE_LANCZOS)
				if img == null:
					W = m.get_width()
					H = m.get_height()
					img = Image.create_empty(W * cols, H * 2 * parts.size(), false, m.get_format())
				img.blit_rect(m, Rect2i(0, 0, W, H), Vector2i(j * W, H * (k * 2 + side)))
			_goes(q, o, each - maxi(1, each / 2), c)
		_tell(n, parts[k], c)
	if img: img.save_png("%s/%s%s.png" % [out, n, "_far" if far else ""])
	for t in props: t.queue_free()
	props.clear()
	clear()
	other = null

const KID := [{"file": "child", "wear": ["head_girl_1", "head_girl_1_hair", "dress", "dress_shift", "armsF"]}, {"file": "child", "wear": ["head_boy_1", "head_boy_1_hair", "tunicA", "trousers", "arms"]}, {"file": "youth", "wear": ["head_girl_2", "head_girl_2_hair", "dress", "dress_trim", "dress_shift", "boots", "armsF"]},
	{"file": "youth", "wear": ["head_boy_2", "head_boy_2_hair", "tunicB", "tunicB_trim", "trousers", "boots", "arms"]}]

## Four children beside a grown man and woman: standing, walking, running, from before, from the side, from behind; and their faces near by.
func _kids() -> void:
	var mid := spot(2.0)
	for v: float in [0.0, 1.0, 3.2]:
		var img: Image
		for i in 6: _one(KID[i] if i < 4 else LOOKS[[3, 0][i - 4]], "farmer", mid + Vector3(-v * 0.7 - 0.3, 0, (i - 2.5) * 0.95), 1.57)
		for side in 3:
			for t in 40 if side == 0 else 1:
				for q in row: _goes(q, {"v": v, "floor": level}, 1, {})
			eye = [[0.35, 1.45, 2.8][side], 6.4, 1.1, 0.80]
			lens = 34.0
			var m := await picture()
			if img == null: img = Image.create_empty(m.get_width(), m.get_height() * 3, false, m.get_format())
			img.blit_rect(m, Rect2i(0, 0, m.get_width(), m.get_height()), Vector2i(0, side * m.get_height()))
		img.save_png("%s/kids_%d.png" % [out, v * 10])
		clear()
	var face: Image
	for i in 4:
		var q := _one(KID[i], "farmer", mid, 1.57)
		_goes(q, {"floor": level}, 30, {})
		for side in 2:
			eye = [[0.35, 1.45][side], 1.1, q.fig.size * 1.80 + 0.1, q.fig.size * 1.70]
			lens = 30.0
			var m := await picture()
			if face == null: face = Image.create_empty(m.get_width() * 4, m.get_height() * 2, false, m.get_format())
			face.blit_rect(m, Rect2i(0, 0, m.get_width(), m.get_height()), Vector2i(i * m.get_width(), side * m.get_height()))
		clear()
	face.save_png("%s/kids_faces.png" % out)

## What is on their heads: each on three heads, from before, the side and behind.
func _hats() -> void:
	var mid := spot(2.0)
	for h: String in ["life_kerchief_1", "life_kerchief_2", "life_kerchief_3", "life_kerchief_4", "life_cap_1", "life_cap_2", "life_cap_3", "life_cap_4", "life_straw"]:
		if not on(h): continue
		var img: Image
		var heads: Array = [["head_f1", 3], ["head_dagny", 3], ["head_vigdis", 3]] if "kerchief" in h else [["head_m1", 0], ["head_eyvind", 0], ["head_mundi", 0]]
		for i in 3:
			var L: Dictionary = LOOKS[heads[i][1]].duplicate(true)
			L.wear[0] = heads[i][0]
			L.wear[1] = heads[i][0] + "_hair"
			L["hat"] = h
			var q := _one(L, "farmer", mid, 1.57)
			_goes(q, {"floor": level}, 20, {})
			for side in 3:
				eye = [[0.35, 1.45, 2.7][side], 1.5, 1.85, 1.66]
				lens = 26.0
				var m := await picture()
				if img == null: img = Image.create_empty(m.get_width() * 9, m.get_height(), false, m.get_format())
				img.blit_rect(m, Rect2i(0, 0, m.get_width(), m.get_height()), Vector2i((i * 3 + side) * m.get_width(), 0))
			clear()
		img.save_png("%s/%s.png" % [out, h])
	var i := 0      # and four in caps beside each other, near and at twelve metres
	for h: String in ["life_cap_1", "life_cap_2", "life_cap_3", "life_cap_4"]:
		var L: Dictionary = LOOKS[[0, 2, 4, 1][i]].duplicate(true)
		L["hat"] = h
		_goes(_one(L, "farmer", mid + Vector3(0, 0, (i - 1.5) * 0.8), 1.57 + 0.5 * (i - 1.5)), {"floor": level}, 1, {})
		i += 1
	ticks(20)
	for far: float in [3.4, 12.0]:
		eye = [0.35, far, 1.9, 1.35]
		lens = 54.0
		ticks(2)
		await snap("hats_%d" % far)
	clear()

## As they go with something: at a walk, four pictures from before, from the side and from behind.
func _load(n: String) -> void:
	var i := int(main.args.get("who", 3 if n in ["washing", "yoke", "spin", "basket"] else 0))
	var q := _one(LOOKS[i], "farmer", spot(2.0) - Vector3(6, 0, 0), 1.57)
	q.v = 1.25
	var o := {"load": n, "v": q.v, "floor": level} if n != "spin" else {"work": "spin", "v": q.v, "floor": level}
	if n == "chest":
		other = _one(LOOKS[2], "farmer", q.p + Vector3(0, 0, 1.68), 1.57)
		other_o = {"load": "chest_other", "v": q.v, "floor": level}
	mark = func() -> Array: return [q.p, 1.57]
	var img: Image
	for j in 4:
		for t in 34 if j == 0 else 16:
			q.p.x += q.v * S
			if other: other.p.x += q.v * S
			_goes(q, o, 1, {})
		for side in 3:
			eye = [[0.5, 1.6, 2.7][side], 3.6, 1.35, 0.90]
			lens = 38.0
			var m := await picture()
			m.resize(m.get_width() / 2, m.get_height() / 2, Image.INTERPOLATE_LANCZOS)
			if img == null: img = Image.create_empty(m.get_width() * 4, m.get_height() * 3, false, m.get_format())
			img.blit_rect(m, Rect2i(0, 0, m.get_width(), m.get_height()), Vector2i(j * m.get_width(), side * m.get_height()))
	img.save_png("%s/load_%s.png" % [out, n])
	var mid := spot(2.0)
	mark = func() -> Array: return [mid, 1.57]
	clear()
	other = null

## What ten at their work take of the processor beside ten who stand, in turn, five times.
func _cost() -> void:
	var names: Array = DoingsOf.ALL.keys()
	for i in 10: _one(LOOKS[i % 5], "farmer", spot(2.0) + Vector3(-(i / 5) * 1.6, 0, (i % 5 - 2) * 1.5), 1.57)
	eye = [0.0, 9.0, 2.2, 0.9]
	lens = 50.0
	var had := {"stand": [], "old": [], "new": []}
	for again in 0 if str(main.args.cost) == "each" else 5:
		for kind: String in ["stand", "old", "new"]:
			for warm in 2:
				var t := 0
				for f in 60:
					for i in 10:
						var o := {"floor": level}
						if kind == "old": o.work = Ways.DO.keys()[(i + again) % Ways.DO.size()]
						if kind == "new": o.work = names[(i * 3 + again * 7) % names.size()]
						var t0 := Time.get_ticks_usec()
						Man.worker(row[i], S, main.hero, o)
						t += Time.get_ticks_usec() - t0
						row[i].fig.position = row[i].p
					ticks(1)
				if warm: had[kind].append(t / 60.0)
	if str(main.args.cost) == "each":      # every one of them, ten at it
		for n: String in [""] + names + Ways.DO.keys():
			if n and not on(n): continue
			var best := 1e9
			for warm in 4:
				var t := 0
				for f in 30:
					for i in 10:
						var t0 := Time.get_ticks_usec()
						Man.worker(row[i], S, main.hero, {"floor": level, "work": n})
						t += Time.get_ticks_usec() - t0
						row[i].fig.position = row[i].p
					ticks(1)
				if warm: best = minf(best, t / 30.0)
			say("ten %-12s %5.0f microseconds a frame" % [n if n else "stand", best])
		clear()
		return
	for k: String in had:
		had[k].sort()
		say("ten %-6s %5.0f microseconds a frame (%.0f to %.0f)" % [k, had[k][2], had[k][0], had[k][4]])
	clear()

## Some way off he is posed only some twenty times a second (Man.paces) and glides between: does what he holds go as smoothly as he does? Of each doing ten seconds, three times over: posed in every picture, gliding, and with
## what he holds let be between the poses (as it was until 2026-12-31). Told: the hardest jerk of a thing in his hands, cm from the way it was going, in one picture.
func _glides() -> void:
	const EVERY := 0.044
	for n: String in DoingsOf.ALL:
		if not on(n): continue
		var R := Doings.row(n)
		if not (R.has("mid") or R.has("hafted") or R.has("bears")): continue
		var said := "glides %-12s" % n
		for way in 3:
			seed(7)
			var q := _one(LOOKS[2], "farmer", spot(2.0), 1.57)
			Man.of(q.fig)._seed = 11.0
			var was := {}
			var due := 0.0
			var worst := 0.0
			var most := []
			for f in 600:
				var m := Man.of(q.fig)
				due += 1.0 / 60.0
				if way and f > 5 and due + 0.008 < EVERY: m.glide(1.0 / 60.0, q.p, q.yaw)
				else:
					if way and f > 5: m.paces(EVERY, 1.0 / 60.0, q.p, q.yaw)
					Man.worker(q, due, main.hero, {"floor": level, "work": n})
					due = 0.0
					if way == 2: m._way_on.clear()
				main.step(1.0 / 60.0)
				var A: Doings.At = m.doing
				var all: Array = A.extra.values() + A.borne
				if R.has("hafted"): all.append(A.things.R)
				for t: Node3D in all:
					var at := t.global_transform * Vector3(0, 0.5 if R.has("hafted") and t == A.things.R else 0.0, 0)
					var w: Array = was.get(t, [])
					if not t.visible: w = []
					else:
						w.append(at)
						if w.size() > 3: w.pop_front()
						if w.size() == 3 and f > 90: most.append((w[2] - w[1] * 2.0 + w[0]).length() * 100.0)
						if main.args.has("tell") and way <= int(main.args.tell) and w.size() == 3 and f > 90 and most[-1] > 8.0: say("   %s %d: %s %.2f  %.0f cm" % [n, way, "%s %s" % [A.part, A.extra.find_key(t)], A.u, most[-1]])
					was[t] = w
			most.sort()
			if most.size(): said += "  %s %5.2f (one in a hundred %5.2f)" % [["posed", "gliding", "let be"][way], most[-1], most[int(most.size() * 0.99)]]
			row.erase(q)
			Doings.end(Man.of(q.fig))
			q.fig.queue_free()
		say(said)

## Does a hand snap over in one picture, as when it is asked to turn further than a wrist goes? Each part of each doing twice, in every picture but the first few of a part, which the test itself begins anew: the hardest jerk of either hand (cm from the way it was going, at a point a
## hand's length out along the thumb), where it comes, and how many over five.
func _snaps() -> void:
	for n: String in DoingsOf.ALL:
		if not on(n): continue
		seed(7)
		var i := int(WHO.get(n, 2))
		var q := _one(LOOKS[i] if not KIDS.has(n) else KID[KIDS[n]], "farmer", spot(2.0), 1.57)
		for p: String in Doings.row(n).parts:
			var was := {"R": [], "L": []}
			var worst := ["", 0.0, 0.0]
			var many := 0
			var many_at := {}
			var A: Doings.At
			var f := 0
			var turns := 0
			var u0 := 0.0
			while turns < 3 and f < 1500:
				Man.worker(q, S, main.hero, {"floor": level, "work": n})
				main.step(S)
				A = Man.of(q.fig).doing
				if f == 0 or A.part != p: _to_part(A, p)
				if A.u < u0: turns += 1
				u0 = A.u
				f += 1
				for s: String in ["R", "L"]:
					var w: Array = was[s]
					w.append(q.fig.to_local(q.fig.place(s).global_transform * Vector3(0, 0.10, 0)))
					if w.size() > 3: w.pop_front()
					if w.size() < 3 or turns < 1 or A.u < 0.035: continue
					var d := (w[2] - w[1] * 2.0 + w[0] as Vector3).length() * 100.0
					if d > worst[1]: worst = [s, d, A.u]
					if d > 5.0:
						many += 1
						many_at["%s %.2f" % [s, A.u]] = true
			if worst[1] > 2.5: say("snaps %-13s %-8s %s %5.1f at %.2f   over five: %d  %s" % [n, p, worst[0], worst[1], worst[2], many, ", ".join(many_at.keys().slice(0, 9))])
		row.erase(q)
		Doings.end(Man.of(q.fig))
		q.fig.queue_free()

## From one part to the next, as the plan has them: how hard his hands jerk in the first moments of each.
func _joins() -> void:
	for n: String in DoingsOf.ALL:
		if not on(n): continue
		seed(7)
		var i := int(WHO.get(n, 2))
		var q := _one(LOOKS[i] if not KIDS.has(n) else KID[KIDS[n]], "farmer", spot(2.0), 1.57)
		var was := {"R": [], "L": []}
		var last := ""
		var since := 0.0
		var worst := {}
		for f in 3600:
			Man.worker(q, S, main.hero, {"floor": level, "work": n})
			main.step(S)
			var A := Man.of(q.fig).doing
			if A.part != last:
				last = A.part
				since = 0.0
			since += S
			for s: String in ["R", "L"]:
				var w: Array = was[s]
				w.append(q.fig.to_local(q.fig.place(s).global_transform * Vector3(0, 0.10, 0)))
				if w.size() > 3: w.pop_front()
				if f < 90 or since > 0.6: continue
				var d := (w[2] - w[1] * 2.0 + w[0] as Vector3).length() * 100.0
				if d > worst.get(last, 0.0): worst[last] = d
		var L := []
		for p: String in worst: if worst[p] > 5.0: L.append("%s %.0f" % [p, worst[p]])
		if L.size(): say("joins %-13s %s" % [n, ", ".join(L)])
		row.erase(q)
		Doings.end(Man.of(q.fig))
		q.fig.queue_free()

func _to_part(A: Doings.At, p: String) -> void:
	A.part = p
	A.u = 0.0
	A.secs = A.row.parts[p][0]
	A.left = 1
	A.hit = false
	A.own.erase("laid")

func _goes(q: One, o: Dictionary, n: int, c: Dictionary) -> void:
	for i in n:
		var A: Doings.At = Man.of(q.fig).doing
		var was: String = A.part if A else ""
		Man.worker(q, S, main.hero, o)
		q.fig.position = q.p
		if other:
			Man.worker(other, S, main.hero, other_o)
			other.fig.position = other.p
		if A and A.part != was and not c.is_empty(): _to_part(A, was)      # the same part over again
		if A and A.part != was: _to_part(A, was)
		main.step(S)
		secs_played += S
		_count(q, c)

## The hands against where they are wanted, the feet that stand, the hands and the body.
func _count(q: One, c: Dictionary) -> void:
	var m := Man.of(q.fig)
	var A: Doings.At = m.doing
	if A == null: return
	c.n = c.get("n", 0) + 1
	var T: Body.Track = A.row.parts[A.part][1]
	var f := q.fig
	for s: String in ["R", "L"]:
		var w := m.body.cur[Body.RP if s == "R" else Body.LP]
		var g := f.to_local(f.place(s).global_position)
		if (T.has_r if s == "R" else T.has_l):
			var d := g.distance_to(Vector3(w.x, w.y, w.z)) * 100.0
			c.get_or_add(s, []).append(d)
		var a := f.to_local(f.bone("Hips").origin) + Vector3(0, 0.05, 0)
		var b := f.to_local(f.bone("Neck").origin) - Vector3(0, 0.08, 0)
		var e := Geometry3D.get_closest_point_to_segment(g, a, b)
		var in_ := (0.135 - g.distance_to(e)) * 100.0
		in_ = maxf(in_, (0.105 - g.distance_to(f.to_local(f.bone("Head").origin) + Vector3(0, 0.09, 0.02))) * 100.0)
		c.deep = maxf(c.get("deep", 0.0), in_)
		var foot := f.bone("RightToeBase" if s == "R" else "LeftToeBase").origin
		if c.has("f" + s) and foot.y < Y + 0.045 and c["y" + s] < Y + 0.045: c["slide" + s] = c.get("slide" + s, 0.0) + Vector2(foot.x - c["f" + s].x, foot.z - c["f" + s].z).length() * 100.0
		c["f" + s] = foot
		c["y" + s] = foot.y
	if A.row.has("hafted"):      # how far his fist is turned from the haft that goes through it
		var led: bool = A.own.get("led", false)
		var b := f.place("L" if led else "R").global_basis.y.normalized()
		c.get_or_add("haft", []).append(rad_to_deg(acos(clampf(absf(b.dot((A.things.R as Node3D).global_basis.y.normalized())), 0.0, 1.0))))

## In the middle, and what nine in ten keep under.
func _mid(L: Array) -> String:
	if L.is_empty(): return "   -      "
	L.sort()
	return "%4.1f (%4.1f)" % [L[L.size() / 2], L[int(L.size() * 0.9)]]

func _tell(n: String, p: String, c: Dictionary) -> void:
	say("%-12s %-8s off R %s L %s  haft turned %s  feet %.1f %.1f (%.3f)  inside %.1f" % [n, p, _mid(c.get("R", [])), _mid(c.get("L", [])), _mid(c.get("haft", [])), c.get("slideR", 0.0), c.get("slideL", 0.0), c.get("yR", 0.0) - Y, c.get("deep", 0.0)])

## Things in rows, turned a little.
func _things(L: PackedStringArray) -> void:
	var mid := spot(2.0)
	var step: float = float(main.args.get("step", 0.9))
	for i in L.size():
		var t := Fig.thing(L[i])
		if t == null:
			say("no such thing: %s" % L[i])
			continue
		main.add_child(t)
		var b := t.get_aabb()
		t.position = mid + Vector3((i / 7) * -step * 1.2 + 1.0, -minf(0.0, b.position.y), -(i % 7 - 3) * step)
		t.rotation.y = 1.57 - 0.4
	eye = [0.0, 7.4 * step / 0.9, 3.2, 0.5]
	lens = 46.0
	ticks(3)
	await snap("things")
