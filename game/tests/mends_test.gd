extends "res://tests/tries_test.gd"
## What was mended of the faults the ten builds showed (Dale, 2026-12-31), each with a check that failed before:
##   GODOT="--fixed-fps 60" W=960 H=400 T=175 sh tools/run.sh ground=build bot=mends_test part=stairs out=C:/folder most=160
## posts: under a lean-to, a beam and a floor a post of either length stands on what is there and goes up to what is over it, one on another is not sunk into it, and a wall on a footing is offered on its top.
## gables: no purlin of a wind-board stands in the room, a gable over a lower roof leans out as any other, that roof's thatch ends in the gable, no grass by a pushed wall, a log wall's foot between the stones of its footing.
## under: what stood there before the roof ends under it, and is whole again when the roof is gone; a house beside a porch keeps its wall; a window under a slope keeps its opening; a save keeps all of it.
## pushed: walls cut by a slope pushed out and in: where they may, how high, that the roof still leans out over them, a save, and back.
## meet: where a roof's end comes down on a lower roof nothing of it is missing that the lower one does not cover, and nothing of it hangs in the loft under that.
## aims: a loose beam lies on the ground and not in it, a third beam on two that lie side by side, a stair goes up through the opening left in the floor over it, a low roof falls away from the wall that bears it.
## boards: carved boards and horns on the great gable of a hall and nowhere else on it, what he chose with the wheel, that a save keeps it, and Z gives it back.
## ends: joists end in a beam, braces go up to the floor they bear, nothing of a torch hangs through a ceiling, stone ends under a floor, a free lean-to has a board along its high edge, a railing stops at the slope, the short roof goes round a corner, a ship's post is not set up through a roof.
## turns: the ridge of a house that goes round a corner is whole, bent at the peak and nowhere else; two houses that cross have theirs to the middle; a pointed roof has its hat over a fire; the logs of a pushed wall cross with those round the corner.
## opening: a stair's opening in a floor has its frame of planks all round, also in a round tower, and none without the stair or at the edge of a porch; a beam goes on into the wall that is pushed out from under it, and back.
## borne: a post that a roof had cut is whole as soon as a beam lies on its head, and that beam goes on into it; cut again when the beam is gone; no timber lies otherwise than when it is asked anew (the smithy with an open ridge).
## near: every piece of a loft and a tower taken and laid again, and nothing that stands is otherwise than when all that is near is asked, not only what the piece can touch (only=keep,castle: others).
## stairs: from floors half a metre to four and a half over the ground a stair stands on it, goes up and down under his feet, and grows and shrinks as a floor is laid under it and taken again.

func play() -> void:
	main.building(false)
	for q: String in str(main.args.get("part", "stairs,offered,posts,gables,under,pushed,wide,leaf,meet,aims,boards,ends,turns,opening,borne,near")).split(","): await call("_" + q)

func eye(o: Vector3, to: Vector3, name_: String) -> void:
	main.hud.visible = false
	main.free_eye = true
	main.cam.look_at_from_position(O + o, O + to)
	await step(20)
	await pic(name_)
	main.free_eye = false

## A floor so high over the ground on posts, a stair up to its south edge: O is its middle, on the floor.
func _porch(up: float) -> Build.Piece:
	Build.clear()
	flat(0.0, 10.0, up)
	for x: int in [-1, 1]: for z: int in [-1, 1]: Build.place("floorP", O.x + x, O.y, O.z + z, 0.0)
	return Build.place("stair", O.x + 0.0, O.y - W, O.z + 3.2, 0.0)

func _stairs() -> void:
	for up: float in [0.5, 0.75, 1.0, 1.6, 2.2, 2.8, 3.1, 3.6, 4.1, 4.6]:
		var s := _porch(up)
		if not want(s != null, "a stair to a floor %.2f up" % up): continue
		var foot := Treads.foot_at(s)
		var g := Land.height(foot.x, foot.z)
		var body: AABB = s.X * s.mesh.get_aabb()
		want(absf(foot.y - g) < 0.12 and s.rests, "%.2f up: its foot is %.2f over the ground, %.2f farther down than of old" % [up, foot.y - g, s.foot])
		want(body.position.y < g + 0.02 and body.position.y > g - 0.45, "   and what is drawn of it ends %.2f from it" % (body.position.y - g))
		# whoever goes by Build.deck: up from the ground, and down again
		var y := g
		var most := 0.0
		for i in 80:
			var w := foot.lerp(O + Vector3(0, 0, 1.7), i / 79.0) + Vector3(0, 0, 0.3 * (1.0 - i / 79.0))
			var n := maxf(Land.height(w.x, w.z), Build.deck(w.x, w.z, y))
			most = maxf(most, absf(n - y))
			y = n
		want(y > O.y - 0.05 and most < 0.3, "   up it by its steps: %.2f from the floor, the greatest step %.2f" % [y - O.y, most])
		for fast: bool in [false, true]:
			await tp(O.x + 0.1, foot.z + 3.0, O.x, O.z)
			if fast: key(KEY_SHIFT)
			await _leg(O.x, O.z + 0.4)
			want(h().p.y > O.y - 0.1, "   he %s up: %.2f from the floor" % ["sprints" if fast else "runs", h().p.y - O.y])
			await _leg(O.x, foot.z + 2.0)
			if fast: key(KEY_SHIFT, false)
			want(h().p.y < O.y - up + 0.4 and dist(O.x, foot.z + 2.0) < 0.8, "   and down: %.2f over the ground" % (h().p.y - Land.height(h().p.x, h().p.z)))
		if up > 2.0:      # from under it and from its side it stops him
			h().place(Vector3(O.x - 2.0, g, foot.z - 0.7), PI / 2)
			await _leg(O.x + 2.0, foot.z - 0.7)
			want(h().p.x < O.x - 0.4 or h().p.y > g + 0.4, "   from the side: he stands %.2f aside, %.2f up" % [h().p.x - O.x, h().p.y - g])
		if up in [1.0, 4.1]: await eye(Vector3(4.5, 1.2 - up * 0.4, 6.5), Vector3(0, -up * 0.5, 2.6), "stair_%.0f" % (up * 100.0))
	# a floor laid where its foot is, and taken; a save
	var s := _porch(4.6)
	var was := s.foot
	var at := Treads.foot_at(s) + Vector3(0, 0, -1.0)
	var f := Build.place("floorP", at.x, O.y - W - 0.6, at.z, 0.0)
	want(f != null and s.foot < was - 0.5 and absf(Treads.foot_at(s).y - f.y) < 0.12, "a floor laid under it: its foot %.2f, before %.2f; %.2f over that floor" % [s.foot, was, Treads.foot_at(s).y - (f.y if f else 0.0)])
	var rows_: Array = JSON.parse_string(JSON.stringify(Build.save()))
	var now := s.foot
	Build.clear()
	Build.load_saved(rows_)
	for p in Build.parts:
		if p.k == "stair": s = p
		if p.k == "floorP" and p.z > O.z + 2.0: f = p
	want(absf(s.foot - now) < 0.01 and s.h > 0.0, "read from a save: %.2f, held %.0f" % [s.foot, s.h])
	var goes := Build.hung_on(f)
	Build.take(f)
	await secs(1.0)
	want(Build.of(s) != null and absf(s.foot - was) < 0.01 and s.rests, "taken again: %.2f, on the ground: %s" % [s.foot, s.rests])
	want(not s in goes, "and it was not told that it would fall")
	var t := Time.get_ticks_usec()
	for i in 200: Treads.foot(s)
	say("   its foot found in %.3f ms" % ((Time.get_ticks_usec() - t) / 200000.0))
	Build.clear()

## Offered where he looks: up to a porch, up to a high floor.
func _offered() -> void:
	for up: float in [0.6, 1.0, 1.6, 2.8, 3.6, 4.4]:
		Build.clear()
		flat(0.0, 10.0, up)
		for x: int in [-2, 0, 2]: for z: int in [-1, 1]: Build.place("floorP", O.x + x, O.y, O.z + z, 0.0)
		main.building(true, "stair")
		Builder.choose("stair")
		var told_ := []
		var good := 0
		for from: Vector3 in [Vector3(0, 0, 6.5), Vector3(2.5, 0, 7.5), Vector3(-3, 0, 6)]:
			h().place(Vector3(O.x + from.x, Land.height(O.x + from.x, O.z + from.z), O.z + from.z), PI)
			main.view.y = NAN
			await _see(O + Vector3(0, -up * 0.45, 2.6))
			var g := Builder.ghost
			var ok: bool = g != null and g.held and Builder.state == "good" and absf(g.y + W - O.y) < 0.1 and absf(g.z - 1.2 - O.z - 2.0) < 0.1 and cos(g.a) > 0.98
			good += int(ok)
			if not ok: told_.append("from %s: %s" % [from, "nothing" if g == null else "%s turned %.2f %s" % [(g.at() - O).snapped(Vector3.ONE * 0.1), g.a, Builder.state]])
			if from.x == 0.0 and up in [1.0, 4.4]:
				main.hud.visible = false
				await pic("offered_%.0f" % (up * 100.0))
		want(good >= 2, "a floor %.1f up: a stair to its edge at %d of 3 looks %s" % [up, good, told_])
		main.building(false)
	Build.clear()

## He stands there and looks at a point: what is offered him of that kind.
func offer(k: String, from: Vector3, to: Vector3) -> Snap.Ghost:
	main.building(true, k)
	Builder.choose(k)
	var g := Vector3(O.x + from.x, 0, O.z + from.z)
	g.y = maxf(Land.height(g.x, g.z), Build.deck(g.x, g.z, O.y + from.y))
	h().place(g, atan2(O.x + to.x - g.x, O.z + to.z - g.z))
	main.view.y = NAN
	await _see(O + to)
	return Builder.ghost

func said(g: Snap.Ghost) -> String: return "nothing" if g == null else "%s at %s turned %.2f held %s %s, %.2f high" % [g.k, (g.at() - O).snapped(Vector3.ONE * 0.01), g.a, g.held, Builder.state, Build.make(g.k, g.x, g.y, g.z, g.a, g.cut).K.s[1].y]

func _posts() -> void:
	# a lean-to low over the ground, a beam and a floor higher up: [name, how high it is over the ground, what lies there]
	for q: Array in [["a lean-to", 1.6], ["a lean-to", 1.8], ["a lean-to", 2.0], ["a beam", 1.8], ["a beam", 2.3], ["a floor", 2.2]]:
		Build.clear()
		rows = []
		flat(0.0, 10.0, 0.2)
		var up: float = q[1] - 0.2
		if q[0] == "a lean-to":
			floors("floor", -2, 2, -2, 2)
			room("wall", -2, 2, -2, 2)
			for z: int in [-1, 1]: P("roofL", 3, up, z, H)
		elif q[0] == "a beam":
			P("stoneT", 3, -0.2, -2)      # what bears it at its far end
			for z: int in [-1, 1]: P("beam", 4, up, z, H)
			P("post", 4, up - 2.8, -2)
		else:
			P("post", 2, up - 2.8, -2)
			P("post", 2, up - 2.8, 2)
			P("floor", 3, up, -1)
			P("floor", 3, up, 1)
		stand_all()
		for k: String in ["post", "postS"]:
			var gap: float = q[1]
			if k == "postS" and gap > 1.84: continue
			var g := await offer(k, Vector3(7.6, 0, 3.4), Vector3(4, 0.4, 2))
			var ok := g != null and Builder.state == "good" and Vector2(g.x - O.x - 4.0, g.z - O.z - 2.0).length() < 0.1
			var p := Build.place(k, g.x, g.y, g.z, g.a, 0, g.cut) if ok else null
			var body: AABB = p.X * p.mesh.get_aabb() if p else AABB()
			var over := body.end.y - O.y - up
			want(p != null and body.position.y < O.y - 0.15 and over > -0.35 and over < 0.12, "under %s %.2f over the ground, a %s one: from %.2f under its foot to %.2f over what it bears; %s" % [q[0], gap, "tall" if k == "post" else "short", O.y - 0.2 - body.position.y, over, said(g)])
			if p: Build._drop(p)
		main.building(false)
	# one on another
	Build.clear()
	flat(0.0, 10.0, 0.2)
	Build.place("floor", O.x + 1, O.y, O.z + 1, 0.0)
	Build.place("post", O.x + 2, O.y, O.z + 2, 0.0)
	var g := await offer("post", Vector3(5.0, 0, 6.0), Vector3(2, W + 0.5, 2))
	want(g != null and absf(g.y - O.y - W) < 0.05, "one on another: " + said(g))
	main.building(false)
	# a wall on a footing: looked at the middle of it, from outside and from on top
	for up: float in [0.25, 0.6, 1.1]:
		Build.clear()
		flat(0.0, 10.0, up)
		for x: int in [-1, 1]: for z: int in [-1, 1]: Build.place("found", O.x + x, O.y, O.z + z, 0.0)
		var good := 0
		var other := []
		for from: Array in [[Vector3(0.5, 0, 7), 1.0], [Vector3(3, 0, 6), 1.4], [Vector3(-2, 0, 7), 0.7], [Vector3(-1, 0, -1), 1.0], [Vector3(1, 0, -1.4), 1.3]]:
			g = await offer("logs", from[0], Vector3(1, from[1], 2))
			if g != null and absf(g.y - O.y) < 0.05: good += 1
			else: other.append(said(g))
		want(good == 5, "a wall on a footing %.2f high: on its top at %d of 5 looks %s" % [up, good, other])
		main.building(false)
	Build.clear()

func _gables() -> void:
	for n: String in ["windFoot", "windUp", "windFootL", "windUpL", "windFootS", "windUpS"]:
		var b := Shades.mesh(n).get_aabb()
		want(b.position.x > -Eaves.OUT - 0.012, "%s begins %.3f from its board: %.3f into the room behind boards" % [n, -b.position.x, -b.position.x - Eaves.OUT])
	# a house whose gable stands over the roof of a porch as wide as it is
	Build.clear()
	rows = []
	flat(0.0, 10.0, 0.25)
	floors("found", -2, 2, -2, 2)
	room("logs", -2, 2, -2, 2, {Vector2i(1, 2): ["door", 0]})
	roof_z("roof", -2, 2, -2, 2, W)
	for z: int in [-2, 2]: gables("gable", 0, W, z)
	for x: int in [-1, 1]: P("roofL", x, W - 1, 3, 0.0)
	posts([[-2, 4], [2, 4]], 0.0)
	push(-2, 0, -1, 2)
	push(-2, 0, 1, 2)
	stand_all()
	await step(4)
	var ends_ := {}
	for p in Build.parts:
		if p.k != "roof": continue
		var out_: Vector3 = p.X.basis.x * (1.0 if p.eaves & Eaves.RIGHT else -1.0 if p.eaves & Eaves.LEFT else 0.0)
		ends_[(p.at - O).snapped(Vector3.ONE * 0.1)] = roundi(out_.z)
	want(ends_.size() == 4 and ends_.keys().all(func(v: Vector3) -> bool: return ends_[v] == int(signf(v.z))), "a gable over a lower roof leans out as the free one does: %s" % ends_)
	var low := Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "roofL")
	want(low.size() == 2 and low.all(func(p: Build.Piece) -> bool: return p.eaves & Eaves.WALLED != 0), "the porch's thatch ends in the gable")
	var logs := Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "logs" and p.out == 0)
	want(logs.size() > 3 and logs.all(func(p: Build.Piece) -> bool: return p.mesh.get_aabb().position.y < -0.08), "the lowest logs go down between the stones: %s" % [logs.map(func(p: Build.Piece) -> float: return snappedf(p.mesh.get_aabb().position.y, 0.01))])
	var by := 0
	for i in 9: for k in 2: by += int(Build.covers(O.x - 2.6 - 0.3 * k, O.z - 1.6 + 0.4 * i))
	want(by == 18, "no grass within 0.3 of a pushed wall: %d of 18 places" % by)
	Build.clear()

func high(p: Build.Piece) -> float: return minf(p.K.s[2].y, p.K.s[3].y) if p.K.fam == "W" else p.K.s[1].y

func the(k: String, x: float, y: float, z: float) -> Build.Piece:
	for p in Build.parts: if p.k == k and p.at.distance_to(O + Vector3(x, y, z)) < 0.1: return p
	return null

func _under() -> void:
	Build.clear()
	rows = []
	flat(0.0, 10.0, 0.2)
	# the house, with a wing of its own beside where the porch will be, and the porch's walls and posts
	floors("floor", -2, 2, -4, 2)
	floors("floor", 2, 4, 2, 6)
	room("wall", -2, 2, -4, 2)
	P("logs", 3, 0, 2)                     # the wing's wall, beside the porch: the wing's floor lies behind it
	P("logs", 4, 0, 3, H)
	P("daub", 4, 0, -1, H)                 # under the porch's edge
	P("window", 3, 0, -2)                  # at its end
	P("window", 4, 0, -3, H)
	P("post", 4, 0, 0)
	P("post", 4, 0, -2)
	P("post", 4, 0, 2)                     # at the wing's corner: it goes with the wing
	roof_z("roof", -2, 2, -4, 2, W)
	stand_all()
	var was := {}
	for p in Build.parts: was[p.id] = high(p) if p.K.fam in ["W", "P"] else 0.0
	var low: Array[Build.Piece] = []
	for z: int in [1, -1, -3]: low.append(Build.place("roofL", O.x + 3, O.y + W - 1, O.z + z, H))
	want(not low.has(null), "the porch's roof is held")
	var over := func(k: String, x: float, z: float) -> float: return high(the(k, x, 0, z)) - (W - 1)
	want(absf(over.call("daub", 4, -1)) < 0.06 and absf(over.call("post", 4, 0)) < 0.08 and absf(over.call("post", 4, -2)) < 0.08, "the wall and the posts under its edge end there: %.2f, %.2f, %.2f over its foot" % [over.call("daub", 4, -1), over.call("post", 4, 0), over.call("post", 4, -2)])
	want(absf(over.call("window", 4, -3)) < 0.06, "the window under its edge too: %.2f" % over.call("window", 4, -3))
	want(over.call("logs", 3, 2) > 0.9 and over.call("logs", 4, 3) > 0.9 and over.call("post", 4, 2) > 0.9, "the wing beside it keeps its walls whole, and the post at its corner: %.2f, %.2f, %.2f" % [over.call("logs", 3, 2), over.call("logs", 4, 3), over.call("post", 4, 2)])
	want(Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "wall").all(func(p: Build.Piece) -> bool: return high(p) > W - 0.05), "the house keeps its own")
	var end := the("window", 3, 0, -2)      # between two of the roof's: inside
	want(high(end) < W - 0.9 and end.K.cut != null, "the window between two slopes ends under them: %.2f" % high(end))
	var o := O + Vector3(3, 1.5, -4.0)
	want(Build.ray(end, o, Vector3.BACK, 0.0, 5.0, 0.05) > 4.9, "one sees through its opening")
	var all := Build.save()
	var text := JSON.stringify(all)
	Build.clear()
	Build.load_saved(JSON.parse_string(text))
	want(JSON.stringify(Build.save()) == text, "a save keeps it so")
	# read again, and then the roof gone: whole as they were laid, those of a save that says nothing of it as they stood
	var heights := func() -> Dictionary:
		var o_ := {}
		for p in Build.parts: if p.K.fam in ["W", "P"]: o_["%s %s" % [p.k, (p.at - O).snapped(Vector3.ONE * 0.05)]] = snappedf(high(p), 0.05)
		return o_
	var none_of := func() -> void: for p: Build.Piece in Build.parts.filter(func(q: Build.Piece) -> bool: return q.k == "roofL"): Build._drop(p)
	var cut: Dictionary = heights.call()
	none_of.call()
	var short := Build.parts.filter(func(p: Build.Piece) -> bool: return p.K.fam in ["W", "P"] and absf(high(p) - W) > 0.02)
	want(short.is_empty(), "read from a save and the roof then taken, all are as high as they were: %s" % [short.map(func(p: Build.Piece) -> String: return "%s %.2f" % [told_of(p), high(p)])])
	var older: Array = JSON.parse_string(text)
	for r: Array in older: if r.size() > 10: r.resize(8 if int(r[8]) == 0 else 9)
	Build.clear()
	Build.load_saved(older)
	var had: Dictionary = heights.call()
	none_of.call()
	want(had == cut and heights.call() == cut, "a save from before says nothing of it: read as it stood, and so it stays")
	Build.clear()
	Build.load_saved(JSON.parse_string(text))
	var up := the("post", 4, 0, 0)
	Moved.take_up(up)
	want(Moved.rows[0][1].size() > 10, "one cut short is taken up with what it was")
	var g := Snap.Ghost.new()
	g.k = "post"
	g.x = O.x - 6.0
	g.y = O.y - 0.2
	g.z = O.z
	g.h = 1.0
	var why: String = Moved.set_down(g)
	var there := the("post", -6, -0.2, 0)
	want(why == "" and there != null and there.base == null and high(there) > W - 0.05, "and set down in the open it is whole, and nothing is left of that: %s" % (why if there == null else "%.2f" % high(there)))
	Build.clear()
	stand_all()
	low = []
	for z: int in [1, -1, -3]: low.append(Build.place("roofL", O.x + 3, O.y + W - 1, O.z + z, H))
	for p in low: Build._drop(p)
	var other := Build.parts.filter(func(p: Build.Piece) -> bool: return p.K.fam in ["W", "P"] and (absf(high(p) - W) > 0.02 or p.K0.cut != null and not p.K0.cut.whole()))
	want(other.is_empty(), "the roof gone again, all are as high as they were: %s" % [other.map(func(p: Build.Piece) -> String: return "%s %.2f" % [told_of(p), high(p)])])
	# posts between two slopes that do not meet, which bear a small roof over the smoke; and one under a ridge
	Build.clear()
	rows = []
	floors("floor", -2, 4, -3, 3)
	for z: int in [-3, 3]: for x: int in [-1, 1, 3]: P("wall", x, 0, z)
	for x: int in [0, 2]: for z: int in [-1, 1]: P("beam", x, W, z * 2, H)
	for x: int in [0, 2]: P("beam", x, W, 0, H)
	P("post", 0, W, -1)
	P("post", 0, W, 1)
	P("postS", 2, W, 0)
	stand_all()
	for x: int in [-1, 1]: for s: int in [-1, 1]: Build.place("roof", O.x + x, O.y + W, O.z + 2 * s, 0.0 if s > 0 else PI)
	want(high(the("post", 0, W, -1)) > W - 0.05 and high(the("post", 0, W, 1)) > W - 0.05, "posts at the slopes' free top edges go on up: %.2f, %.2f" % [high(the("post", 0, W, -1)), high(the("post", 0, W, 1))])
	# the gable of a great house: walls of the second storey first, then the roof
	Build.clear()
	rows = []
	for x: int in [-3, -1, 1, 3]:
		P("logs", x, 0, 0)
		P("wall", x, W, 0)
	roof_z("roof", -4, 4, -2, 2, W)
	stand_all()
	var tall := Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "wall").map(func(p: Build.Piece) -> String: return "%d: %.2f to %.2f" % [roundi(p.x - O.x), p.K.s[2].y, p.K.s[3].y])
	want(tall == ["-3: 0.05 to 2.03", "-1: 2.03 to 2.80", "1: 2.80 to 2.03", "3: 2.03 to 0.05"], "a great gable's walls, laid first, end along the slopes: %s" % [tall])
	Build.clear()

## A hall as wide as eight metres whose gable has a storey of walls cut to the slopes, a lean-to with walls cut flat.
func _hall() -> void:
	Build.clear()
	rows = []
	flat(0.0, 10.0, 0.25)
	floors("floor", -4, 6, -4, 4)
	room("logs", -4, 4, -4, 4, {Vector2i(1, 4): "door"})
	for x: int in [-3, -1, 1, 3]:
		P("wall", x, W, 4)
		P("wall", x, W, -4)
	for x: int in [-1, 1]: P("wall", x, 0, 0)
	roof_z("roof", -4, 4, -4, 4, W)
	for z: int in [-4, 4]: gables("gable", 0, W + 2, z)
	for z: int in [-3, -1, 1, 3]:
		P("roofL", 5, W - 1, z, H)
		P("window" if absi(z) == 1 else "daub", 6, 0, z, H)
	stand_all()

func _pushed() -> void:
	_hall()
	await step(4)
	for q: Array in [["wall", -3, W, 4, 1, 1], ["wall", -1, W, 4, 1, 1], ["wall", 3, W, -4, -1, 1], ["daub", 6, 0, 3, 1, 2], ["window", 6, 0, -1, 1, 2], ["wall", 1, W, 4, -1, 2]]:
		var p := the(q[0], q[1], q[2], q[3])
		if p == null:
			want(false, "%s stands there" % [q])
			continue
		var most := 0
		var no := ""
		for i in 2:
			no = Build.push(p, q[4])
			if no != "": break
			most += 1
		want(most == q[5], "%s at %s goes %d of 2 steps %s%s" % [q[0], Vector3(q[1], q[2], q[3]), most, "out" if q[4] * signf(q[3] if q[0] == "wall" else 1.0) > 0 else "in", " (%s)" % no if no else ""])
	want(Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "roof" and absf(p.z - O.z) > 2.5).all(func(p: Build.Piece) -> bool: return p.eaves & (Eaves.LEFT | Eaves.RIGHT) != 0), "the roof still leans out over them")
	var text := JSON.stringify(Build.save())
	var bays := Build.parts.map(func(p: Build.Piece) -> String: return p.bay.key() if p.bay else "-")
	Build.clear()
	Build.load_saved(JSON.parse_string(text))
	want(JSON.stringify(Build.save()) == text and Build.parts.map(func(p: Build.Piece) -> String: return p.bay.key() if p.bay else "-") == bays, "a save keeps them so")
	Build.clear()

## A gable in one piece for either half of a hall eight metres wide; beside walls that stand there; under a low roof; nothing laid into it; what it was, after a save.
func _wide() -> void:
	_bare(["roof", 4])
	var room := func(q: Build.Piece) -> String: return "%.1f to %.1f, %.1f high" % [q.K.s[0].x, q.K.s[1].x, q.K.s[2].y]
	for x: int in [3, 1]:
		var g := _try("gable", x, W, 4, 0.0)
		want(g != null and g.K.cut != null and absf(g.K.s[1].x - g.K.s[0].x - 4.0) < 0.05 and absf(g.K.s[2].y - 4.0) < 0.05, "looked for at %d it fills the half: %s" % [x, room.call(g) if g else "no room"])
	var p := _lay_one("gable", 3, W, 4, 0.0)
	want(p != null and p.h > 0.0 and _lay_one("gable", -3, W, 4, PI) != null, "both halves are held")
	want(_try("gable", 1, W, 4, 0.0) == null, "no second one in it")
	want(_try("wall", 3, W, 4, 0.0) == null, "nor a wall in its low end")
	var other := _lay_one("gable", 1, W, -4, 0.0)      # looked for in the middle: known by its foot all the same
	want(other != null and other.at.distance_to(O + Vector3(3, W, -4)) < 0.01 and absf(other.K.s[0].x + 3.0) < 0.05, "it is known by its low end")
	Build.take(other.d)
	var win := _lay_one("window", 1, W, 4, 0.0)
	want(win != null and absf(p.K.s[1].x - p.K.s[0].x - 2.0) < 0.05, "a window laid into it has its place, and the gable ends beside it: %s" % room.call(p))
	Build.take(win.d)
	want(absf(p.K.s[0].x + 3.0) < 0.05 and absf(p.K.s[2].y - 4.0) < 0.05, "the window taken, it fills the half again: %s" % room.call(p))
	win = _lay_one("window", 1, W, 4, 0.0)      # and taken the other way round
	Build.take(p.d)
	Build.take(win.d)
	p = _lay_one("gable", 3, W, 4, 0.0)
	for x: int in [-1, 1]: Build.place("wall", O.x + x, O.y + W, O.z - 4, 0.0)
	var o := _try("gable", 3, W, -4, 0.0)
	want(o != null and o.K.cut == null, "beside walls that stand there it is as it was")
	var text := JSON.stringify(Build.save())
	Build.clear()
	Build.load_saved(JSON.parse_string(text))
	want(JSON.stringify(Build.save()) == text, "a save keeps them")
	_bare(["roofL", 4])
	o = _try("gableL", 1, W, 4, 0.0)
	want(o != null and o.K.cut != null and absf(o.K.s[2].y - 2.0) < 0.05, "under a low roof: %s" % (room.call(o) if o else "no room"))
	_bare(["roof", 3])
	o = _try("gable", 2, W, 4, 0.0)
	want(o != null and o.K.cut != null and absf(o.K.s[1].x - o.K.s[0].x - 3.0) < 0.05, "a hall of six: %s" % (room.call(o) if o else "no room"))
	_bare(["roof", 2])
	o = _try("gable", 1, W, 4, 0.0)
	want(o != null and o.K.cut == null, "a house of four: the piece as it is")

func _bare(of: Array) -> void:
	Build.clear()
	rows = []
	var n: int = of[1]
	flat(0.0, 10.0, 0.25)
	floors("floor", -n, n, -4, 4)
	room("wall", -n, n, -4, 4, {})
	var up := 2.0 * Fit._pitch(of[0])
	for z: int in [-3, -1, 1, 3]:
		var x := n - 1.0
		var y := W
		while x > -0.1:
			if x < 0.5:
				P(of[0], 0, y, z, H)      # one closes over the top
			else:
				P(of[0], x, y, z, H)
				P(of[0], -x, y, z, -H)
			x -= 2.0
			y += up
	stand_all()

func _try(k: String, x: float, y: float, z: float, a: float) -> Build.Piece:
	var at := O + Vector3(x, y, z)
	var R := Build.near(at.x, at.z, 3.2)
	if Snap.taken(Build.KIND[k], at, a, R): return null
	var c := Fit.at(Build.KIND[k], at, a, R)
	return null if c == Fit.NO else Build.make(k, at.x, at.y, at.z, a, c)

func _lay_one(k: String, x: float, y: float, z: float, a: float) -> Build.Piece:
	var q := _try(k, x, y, z, a)
	return Build.place(k, q.x, q.y, q.z, a, 0, q.K.cut) if q else null

## A door to a gallery 2 m wide opens into the house, and he walks by it while it stands open; one to the open ground opens out; and it changes when the rail is laid or taken, or something is set behind it.
func _leaf() -> void:
	Build.clear()
	rows = []
	flat(0.0, 12.0, 1.4)
	floors("floorP", -4, 4, -2, 4)
	room("wall", -4, 4, -2, 2, {Vector2i(1, 2): "door", Vector2i(-4, -1): "door"})
	for x in range(-3, 4, 2): P("rail", x, 0, 4)
	stand_all()
	var d := the("door", 1, 0, 2)
	var side := the("door", -4, 0, -1)
	want(d.inward and not Faces.over(d), "a door to a gallery 2 m wide opens into the house")
	want(side.inward, "one with nothing but a fall before it, too")
	var t := Time.get_ticks_usec()
	for n in 10: Fit.swings_in(d, Build.near(d.x, d.z, 3.4))
	var each := (Time.get_ticks_usec() - t) / 10000.0
	want(each < 6.0, "which way it goes is asked in %.1f ms (11 at first, for every piece laid by it)" % each)
	Build.swing(d.d)
	await step(60)
	for a: float in [-3.0, 3.0]:      # both ways past it
		h().place(O + Vector3(a, 0, 2.7), 0.0)
		await step(10)
		want(await _leg(O.x - a, O.z + 2.7), "he goes along the gallery past the open door, from %d to %d: he is at %s" % [a, -a, (h().p - O).snapped(Vector3.ONE * 0.1)])
	var box := Build.place("chest", O.x + 1.0, O.y, O.z + 1.2, 0.0)
	want(box != null and not d.inward, "a chest set behind it: it opens out")
	Build.take(box.d)
	want(d.inward, "the chest gone, in again")
	var table := Build.place("table", O.x + 1.3, O.y, O.z + 0.2, 0.0)
	want(table != null and d.inward, "a table farther in than it reaches is nothing to it")
	floors("floorP", -4, 4, 4, 6)
	for q: Variant in rows.slice(-4): Build.place(q.k, O.x + q.at.x, O.y + q.at.y, O.z + q.at.z, q.a)
	want(d.inward, "a rail still there: still in")
	for x in range(-3, 4, 2): Build.take(the("rail", x, 0, 4).d)
	want(not d.inward, "the gallery wider and the rail gone: out")
	var text := JSON.stringify(Build.save())
	var was := Build.parts.filter(func(q: Build.Piece) -> bool: return q.k == "door").map(func(q: Build.Piece) -> bool: return q.inward)
	Build.clear()
	Build.load_saved(JSON.parse_string(text))
	want(Build.parts.filter(func(q: Build.Piece) -> bool: return q.k == "door").map(func(q: Build.Piece) -> bool: return q.inward) == was, "a save gives the same: %s" % [was])
	Build.clear()
	flat(0.0, 12.0, 0.25)
	Build.place("floorE", O.x, O.y, O.z, 0.0)
	var o := Build.place("door", O.x, O.y, O.z + 1, 0.0)
	want(o != null and not o.inward, "a door to the open ground opens out")

## A house four by four with a lean-to at both ends, steep and low, thatch and turf; the lean-tos before the house or after it.
func _lean_tos(high: String, look: int, low: String, first: bool) -> void:
	Build.clear()
	rows = []
	flat(0.0, 10.0, 0.25)
	floors("floor", -2, 2, -2, 2)
	room("daub", -2, 2, -2, 2, {Vector2i(1, 2): "door"})
	var rise := 2.0 if low == "roof" or low == "roofT" else 1.0
	var out_ := 0.5 if low == "roofS" else 1.0
	var lay_low := func() -> void: for s: int in [-1, 1]: for z: int in [-1, 1]: P(low, s * (2.0 + out_), W - rise, z, s * H, 0)
	if first: lay_low.call()
	if high == "roofS":
		for x: int in [-1, 1]: for s: int in [-1, 1]: for i in 2: P(high, x, W + i, s * (1.5 - i), 0.0 if s > 0 else PI, look)
	else:
		for x: int in [-1, 1]: for s: int in [-1, 1]: P(high, x, W, s, 0.0 if s > 0 else PI, look)
	for x: int in [-2, 2]: gables("gableL" if high == "roofL" else "gable", x, W, 0, false)
	if not first: lay_low.call()
	stand_all()

## As the card bends a strip past the gable, or the board there (shaders/cut.gdshaderinc, leanOut).
static func _bent(v: Vector3, l: Vector4) -> Vector3:
	var short := l.y > 5.0
	var pitch := l.y - (10.0 if short else 0.0)
	var foot := 0.5 if short else 1.0
	var m := absf(l.w)
	if l.z > 0.0:
		var t := clampf(1.0 + v.x * signf(l.w) / 0.5, 0.0, 1.0) if m > 1.5 else clampf((v.x * signf(l.w) - 0.5) / 0.5, 0.0, 1.0)
		v.y += l.z * t * t * clampf((foot - v.z) * 0.5 / foot, 0.0, 1.0)
	if l.x > 0.0:
		var t := clampf((v.z - l.x + 1.0 - 0.72) / 0.61, 0.0, 1.0)
		var s := t * t * (2.0 - t)
		v.y += s * (clampf(v.y - (l.x - v.z) * pitch, 0.0, 0.35) * 0.20 - 0.36 * 0.12 * pitch)
		v.z += 0.36 * s
	return v

## Of what leans out past the gables: how much is missing that no other roof covers, how much hangs under a lower roof, and how much there is.
func _strips() -> Array:
	var bare := 0
	var hangs := 0
	var n := 0
	var where := Vector3.ZERO
	var roofs := Build.parts.filter(func(q: Build.Piece) -> bool: return q.K.fam in ["R", "r"])
	for p: Build.Piece in roofs:
		for q: Array in p.lean.more:
			if absf(q[2].w) < 0.5 or absf(q[2].w) > 2.5: continue
			var box: Vector4 = q[3]
			var cut: Vector4 = q[4] if q.size() > 4 else Eaves.WHOLE
			for v: Vector3 in (q[0] as Mesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if v.x < box.x or v.x > box.y: continue
				n += 1
				var b := _bent(v, q[2])
				var gone := v.z < box.z or v.z > box.w
				if cut.w < -500.0:
					var t := cut.w + 4096.0
					var i := floorf(t / 8.0 + 0.5)
					gone = gone or v.z > t - 8.0 * i and v.z < i / 8.0 - 4.0 and b.y < cut.x + cut.y * b.x + cut.z * b.z
				var w := p.X * (q[1] as Transform3D) * b
				var under := false
				var deep := false
				for o: Build.Piece in roofs:
					if o == p: continue
					var l := o.inv * w
					var side := absf(l.x - o.K.ox) - o.K.dx
					var along := l.z - o.K.s[0].z
					if side > Eaves.OUT + 0.1 or along > Eaves.FOOT + 0.25 or l.z < o.K.s[2].z - 0.1: continue
					var over := Eaves._sheet(o, w) - w.y
					if over > -0.12 or side > -0.15 and along > -0.1 and over > -0.8: under = true      # beside its corner that goes over this one: there it is that roof's own that is seen
					if side < -0.05 and along < -0.05 and over > 0.42: deep = true
				if gone and not under:
					bare += 1
					where = w - O
				if not gone and deep: hangs += 1
	return [bare, hangs, n, where.snapped(Vector3.ONE * 0.1)]

func _meet() -> void:
	for h_: Array in [["roof", 0], ["roofT", 0], ["roofL", 0], ["roofS", 0], ["roofS", 1]]:
		for low: String in ["roofL", "roof", "roofT", "roofS"]:
			var said_ := []
			for first: bool in [false, true]:
				_lean_tos(h_[0], h_[1], low, first)
				await step(2)
				var r := _strips()
				said_.append(r)
				if low == "roofL" and h_[0] == "roofT" and not first:
					var text := JSON.stringify(Build.save())
					var so := func() -> String: return str(Build.parts.map(func(q: Build.Piece) -> Array: return q.unders.map(func(u: Vector4) -> Vector4: return u.snapped(Vector4.ONE * 0.05))))
					var was: String = so.call()
					Build.clear()
					Build.load_saved(JSON.parse_string(text))
					want(so.call() == was, "a save gives the same ends")
			var lean := Build.parts.filter(func(q: Build.Piece) -> bool: return q.k == h_[0] and absf(q.z - O.z) < 2.0 and absf(q.x - O.x) < 1.1)
			want(lean.all(func(q: Build.Piece) -> bool: return q.eaves & (Eaves.LEFT | Eaves.RIGHT) != 0), "%s %d over %s: every one of its ends leans out" % [h_[0], h_[1], low])
			want(said_[0] == said_[1] and said_[0][0] == 0 and said_[0][1] == 0 and said_[0][2] > 500, "%s %d over %s: of %d points %d are missing in the open (%s), %d hang in the loft%s" % [h_[0], h_[1], low, said_[0][2], said_[0][0], said_[0][3], said_[0][1], "" if said_[0] == said_[1] else "; the lean-tos laid first: %s" % [said_[1]]])
	Build.clear()

# ---- the second round (2026-12-31)

func _under_of(g: Build.Piece) -> float:      # how high the underside of its body is
	var y := 9.0
	for i in g.K.box_half.size(): y = minf(y, (g.K.box_inv[i].affine_inverse().origin.y as float) - g.K.box_half[i].y)
	return g.y + y

func _aims() -> void:
	Build.clear()
	rows = []
	flat(0.0, 10.0, 0.0)
	var told_ := []
	for z: float in [4.0, 5.5, 7.0]:
		var to := Vector3(0.4, 0, z - 5.0)
		to.y = ground(to.x, to.z)
		var g: Snap.Ghost = await offer("beam", Vector3(0, 0, z), to)
		var low := 9.0 if g == null else _under_of(Build.make("beam", g.x, g.y, g.z, g.a)) - Build.ground_at(g.x, g.z)
		told_.append(snappedf(low, 0.01))
	want(told_.all(func(y: float) -> bool: return absf(y) < 0.09), "a loose beam lies on the ground, its underside so far over it: %s" % [told_])
	# one beside it, and a third on the two
	var g1: Snap.Ghost = await offer("beam", Vector3(0, 0, 4.5), Vector3(0, ground(0, 0), 0))
	var one := Build.place("beam", g1.x, g1.y, g1.z, g1.a)
	var g2: Snap.Ghost = await offer("beam", Vector3(0, 0, 4.5), g1.at() - O + one.X.basis.z * 0.45 * signf(one.X.basis.z.z) - Vector3(0, g1.y - Build.ground_at(g1.x, g1.z), 0))
	var gap := absf((one.inv * g2.at()).z) if g2 else 9.0
	want(g2 != null and Builder.state == "good" and gap > 0.2 and gap < 0.45 and absf(g2.y - g1.y) < 0.15, "a beam lies close up to the one that is there: %.2f from it, %s" % [gap, said(g2)])
	Build.place("beam", g2.x, g2.y, g2.z, g2.a)
	var top: Snap.Ghost = await offer("beam", Vector3(0, 0, 4.0), (g1.at() + g2.at()) / 2.0 - O - Vector3(0, 0.05, 0))
	want(top != null and Builder.state == "good" and top.y > g1.y + 0.2 and top.y < g1.y + 0.5 and absf((one.inv * top.at()).z) < 0.45, "and a third on top of the two: %s" % said(top))
	main.building(false)
	# a tower's floor with an opening, and a stair up through it
	Build.clear()
	rows = []
	flat(0.0, 10.0, 0.25)
	floors("found", -3, 3, -3, 3)
	room("logs", -3, 3, -3, 3, {Vector2i(0, 3): ["door", 0]})
	floors("floor", -3, 3, -3, 3, W, [Vector2i(-2, 0)])
	stand_all()
	var good := 0
	told_ = []
	for q: Array in [[Vector3(1.6, 0, 1.8), Vector3(-2, W, 0.2)], [Vector3(1.0, 0, 2.0), Vector3(-2, W, 0.6)], [Vector3(1.8, 0, 0.6), Vector3(-2, 1.4, 0.0)]]:
		var g: Snap.Ghost = await offer("stair", q[0], q[1])
		var ok := false
		if g != null and g.held and Builder.state == "good":
			var up := Build.make("stair", g.x, g.y, g.z, g.a, g.cut)
			var head := up.X * Vector3(0, 0, minf(up.K.dz0, up.K.dz1) if up.K.dy1 > up.K.dy0 else maxf(up.K.dz0, up.K.dz1)) - O
			ok = absf(g.x - O.x + 2.0) < 0.3 and absf(head.z) < 1.3
		good += int(ok)
		if not ok: told_.append(said(g))
	want(good >= 2, "a stair goes up through the opening in the floor over it: %d of 3 looks %s" % [good, told_])
	main.building(false)
	# a low roof out from a wall
	Build.clear()
	rows = []
	flat(0.0, 10.0, 0.25)
	floors("floor", -2, 2, -2, 2)
	room("daub", -2, 2, -2, 2)
	posts([[-2, 4], [0, 4], [2, 4]], 0.0, "postS")
	stand_all()
	good = 0
	told_ = []
	for x: float in [-1.0, 1.0]:
		var g: Snap.Ghost = await offer("roofL", Vector3(x, 0, 8.5), Vector3(x, W - 0.4, 2.8))
		var ok := g != null and Builder.state == "good" and cos(g.a) > 0.98 and absf(g.z - O.z - 3.0) < 0.2
		good += int(ok)
		if not ok: told_.append(said(g))
	want(good == 2, "a low roof falls away from the wall that bears it: %d of 2 %s" % [good, told_])
	main.building(false)
	Build.clear()

func _carved() -> Array:
	var o := []
	for p in Build.parts:
		if not p.K.fam in ["R", "r"] or not p.eaves & (Eaves.LEFT | Eaves.RIGHT): continue
		o.append([p, p.eaves & Eaves.PLAIN == 0])
	return o

func _boards() -> void:
	build("long")
	stand_all()
	await step(4)
	var great := _carved().filter(func(q: Array) -> bool: return q[0].k == "roof" and absf(q[0].z - O.z) < 7.5)
	var small := _carved().filter(func(q: Array) -> bool: return not (q[0].k == "roof" and absf(q[0].z - O.z) < 7.5))
	want(great.size() >= 6 and great.all(func(q: Array) -> bool: return q[1]), "the hall's own two gables are carved, all %d ends of them" % great.size())
	want(small.size() >= 4 and small.all(func(q: Array) -> bool: return not q[1]), "its porch and its lean-tos have plain boards, all %d ends of them" % small.size())
	# Ctrl and Shift and the wheel on the porch, a save, and back
	var porch: Build.Piece = small.filter(func(q: Array) -> bool: return q[0].k == "roof")[0][0]
	var L := Eaves.gable_of(porch)
	want(L.size() == 2, "a porch's gable is the two ends that meet there: %d" % L.size())
	var nums := Build.parts.map(func(p: Build.Piece) -> int: return p.eaves)
	Build.board(L, 1)
	want(L.all(func(p: Build.Piece) -> bool: return p.eaves & Eaves.PLAIN == 0), "the wheel gives the porch carved boards")
	var i := Build.parts.find(porch)
	var text := JSON.stringify(Build.save())
	Build.clear()
	Build.load_saved(JSON.parse_string(text))
	want(Build.parts[i].eaves & Eaves.PLAIN == 0 and Build.parts[i].boards == 1, "a save keeps them")
	Build.board(Eaves.gable_of(Build.parts[i]), -1)
	want(Build.parts.map(func(p: Build.Piece) -> int: return p.eaves) == nums, "and the wheel once more gives what was there")
	want(JSON.stringify(Build.save()).length() < text.length(), "what it has by itself is not kept in the save")
	Build.clear()

## How many of the beams across joists' ends come out on the other side of a wall.
func _through_walls() -> int:
	var o := 0
	for p in Build.parts:
		if not p.k in Dress.JOISTS: continue
		for q: Array in p.lean.more:
			var F: Transform3D = p.X * (q[1] as Transform3D)
			var mid := p.X * Vector3((p.K.s[0].x + p.K.s[3].x) / 2.0, 0, (p.K.s[0].z + p.K.s[3].z) / 2.0)
			for x: float in [-1.0, 1.0]:
				var e := F * Vector3(x, 0, 0)
				for w in Build.near(e.x, e.z, 2.0):
					if w.K.fam != "W" or w.y > p.y - 0.1 or w.y + w.K.s[2].y < p.y - 0.3: continue
					var a := w.inv * e
					var b := w.inv * mid
					if a.z * b.z < 0.0 and absf(a.z) > 0.3 and absf(lerpf(a.x, b.x, a.z / (a.z - b.z))) < 1.0:
						o += 1
						break
	return o

func _ends() -> void:
	var braces := Fit.on_posts(0).surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array
	var wrong := 0
	for v in braces: wrong += int(v.y < -0.6 and absf(v.z) < 0.7)
	want(wrong == 0, "the braces under a floor on posts go up from the post to the floor (%d corners the other way)" % wrong)
	Build.clear()
	rows = []
	flat(0.0, 10.0, 0.25)
	floors("floor", -4, 4, -2, 2)
	room("stoneT", -4, 4, -2, 2)
	floors("floor", -4, 4, -2, 2, W, [Vector2i(1, 1)])
	P("torch", -1, W, 1)
	posts([[8, 1], [10, 1]], 0.0, "postS")
	P("roofT", 9, 1.4, 0)
	floors("floor", -10, -6, -2, 2)
	room("logs", -10, -6, -2, 2)
	floors("floor", -10, -6, -2, 2, W)
	P("rail", -8, W, 1, H)
	roof_x("roof", -10, -6, -2, 2, W)
	stand_all()
	await step(4)
	var beside := the("floor", 1, W, -1)
	want(beside != null and beside.trim.size() > 0, "a beam goes across the ends of the joists at the well of a stair")
	var far := the("floor", -3, W, -1)
	want(far != null and far.trim.size() == 0, "and none where another floor or the wall bears them")
	want(_through_walls() == 0, "and none of them goes out through a wall")
	var torch := the("torch", -1, W, 1)
	want(torch != null and torch.mesh.get_aabb().position.y > -Fit.BOARDS - 0.001, "nothing of a torch hangs through the floor it stands on: %.2f" % (torch.mesh.get_aabb().position.y if torch else 9.0))
	var stones := Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "stoneT")
	var highest: float = stones.map(func(p: Build.Piece) -> float: return p.mesh.get_aabb().end.y).max()
	want(stones.size() == 12 and highest < W + 0.001, "stone ends under the floor that lies on it: the highest at %.3f" % highest)
	var free := Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "roofT")[0] as Build.Piece
	want(free.eaves & Eaves.FREE != 0 and Build.parts.all(func(p: Build.Piece) -> bool: return p.k != "roof" or p.eaves & Eaves.FREE == 0), "a board along the high edge of a lean-to by itself, none at a ridge")
	var rail := the("rail", -8, W, 1)
	want(rail != null and rail.K0.cut != null and rail.X.basis.x.z * (rail.K0.cut.x1 if rail.X.basis.x.z > 0.0 else rail.K0.cut.x0) < 0.2, "a railing ends where the slope comes down to it: %s" % [rail.K0.cut.row() if rail and rail.K0.cut else null])
	for p in Build.parts.filter(func(q: Build.Piece) -> bool: return q.k == "roof"): Build.take(p.d)
	want(rail.K0.cut == null, "and is whole when the roof is gone")
	# the short roof round a tower
	Build.clear()
	rows = []
	flat(0.0, 10.0, 0.25)
	floors("floor", -2, 2, -2, 2)
	for i in 2: room("logs", -2, 2, -2, 2, {}, W * i)
	for i: int in [-1, 1]:
		P("roofS", i, W - 0.4, 2.5, 0.0)
		P("roofS", i, W - 0.4, -2.5, PI)
		P("roofS", 2.5, W - 0.4, i, H)
		P("roofS", -2.5, W - 0.4, i, -H)
	stand_all()
	await step(4)
	var skirt := Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "roofS")
	want(skirt.size() == 8 and skirt.all(func(p: Build.Piece) -> bool: return p.eaves & (Eaves.ROUND_L | Eaves.ROUND_R) != 0 and p.eaves & (Eaves.LEFT | Eaves.RIGHT) == 0), "a short roof round a tower goes round all its corners")
	var on := Build.deck(O.x + 2.6, O.z + 2.4, O.y + 4.0) - O.y
	want(absf(on - (Build.deck(O.x + 1.0, O.z + 2.6, O.y + 4.0) - O.y)) < 0.1, "and he stands as high on the corner as beside it: %.2f" % on)
	# a ship's post at a porch
	build("cross")
	stand_all()
	var at := func(z: float) -> bool: return Eaves.through(Build.KIND.prowP, Transform3D(Basis.IDENTITY, Vector3(O.x + 2.1, Build.ground_at(O.x + 2.1, O.z + z), O.z + z)))
	want(at.call(10.2) and not at.call(11.4), "a ship's post is not set up through a roof, and is half a metre on")
	# the round towers of a castle: a floor that is cut askew ends where the wall is
	build("castle")
	stand_all()
	await step(4)
	want(_through_walls() == 0, "no beam at the joists' ends comes out through a tower's wall (%d)" % _through_walls())
	Build.clear()

## The mended places looked at at full size:  part=look out=C:/folder W=3440 H=1440
func seen(name_: String, from: Vector3, to: Vector3) -> void:
	main.hud.visible = false
	main.free_eye = true
	main.cam.look_at_from_position(O + from, O + to)
	await step(24)
	main.cam.look_at_from_position(O + from, O + to)
	await pic(name_)
	main.free_eye = false

func _look() -> void:
	Build.clear()
	rows = []
	flat(0.0, 10.0, 0.25)
	floors("floor", -2, 4, -4, 2)
	room("wall", -2, 2, -4, 2, {Vector2i(1, 2): ["door", 0], Vector2i(2, -1): "door"})
	P("daub", 3, 0, 2)
	P("window", 4, 0, 1, H)
	P("window", 4, 0, -1, H)
	P("window", 3, 0, -4)
	P("daub", 4, 0, -3, H)
	roof_z("roof", -2, 2, -4, 2, W)
	for z: int in [-4, 2]: gables("gable", 0, W, z)
	for z: int in [1, -1, -3]: P("roofL", 3, W - 1, z, H)
	stand_all()
	h().place(O + Vector3(0, 0, 30), 0.0)
	await step(10)
	await seen("under_out", Vector3(8.0, 1.5, 5.0), Vector3(3.0, 1.2, 0))
	await seen("under_in", Vector3(2.3, 1.6, -3.4), Vector3(4.0, 1.4, 0.4))
	await seen("under_end", Vector3(5.6, 1.5, -8.0), Vector3(2.6, 1.4, -4))
	_hall()
	for q: Array in [["wall", -3, W, 4, 1, 1], ["wall", -1, W, 4, 1, 1], ["wall", 1, W, 4, 1, 1], ["wall", 3, W, 4, 1, 1], ["daub", 6, 0, 3, 1, 2], ["window", 6, 0, -1, 1, 1], ["wall", -1, W, -4, 1, 1], ["wall", -3, W, -4, 1, 1]]:
		for i: int in q[5]: Build.push(the(q[0], q[1], q[2], q[3]), q[4])
	h().place(O + Vector3(0, 0, 40), 0.0)
	await step(10)
	await seen("push_out", Vector3(5.5, 2.4, 11.5), Vector3(0.6, 3.6, 4))
	await seen("push_near", Vector3(-4.6, 3.4, 7.2), Vector3(-1.4, 4.4, 4))
	await seen("push_in", Vector3(0.4, 4.4, -0.8), Vector3(-1.6, 4.2, 4))
	await seen("push_side", Vector3(9.5, 1.7, 7.0), Vector3(5.6, 1.4, 0.6))
	await seen("push_back", Vector3(2.0, 4.2, 1.0), Vector3(-1.8, 4.2, -4))
	for q: Array in [["roofT", 0, "roofL"], ["roof", 0, "roofL"], ["roofS", 1, "roofL"], ["roofL", 0, "roofL"], ["roof", 0, "roofT"], ["roofT", 0, "roofS"]]:
		_lean_tos(q[0], q[1], q[2], false)
		h().place(O + Vector3(0, 0, 40), 0.0)
		await step(6)
		await seen("meet_%s%d_%s" % q, Vector3(5.2, 4.2, 6.4), Vector3(2.0, 3.0, 1.6))
		await seen("meet_%s%d_%s_left" % q, Vector3(-5.6, 4.6, 5.4), Vector3(-2.2, 3.0, 1.6))
	_bare(["roof", 4])
	_lay_one("gable", 3, W, 4, 0.0)
	_lay_one("gable", -3, W, 4, PI)
	h().place(O + Vector3(0, 0, 40), 0.0)
	await step(10)
	await seen("wide_out", Vector3(4.5, 2.4, 13.0), Vector3(0.0, 3.6, 4))
	await seen("wide_in", Vector3(1.4, 4.4, -1.8), Vector3(0.3, 4.6, 4))

## How everything stands that depends on what is beside it.
func _all_as_it_is() -> Dictionary:
	Build._see_openings(true)
	var o := {}
	for p in Build.parts:
		o[p.id] = [p.ends, p.eaves, p.dressed, p.trim.size(), p.lie, p.deep, p.inward, p.K0.cut.row() if p.K0.cut else 0, p.mesh.get_instance_id() if p.mesh and p.k != "stair" and p.K.fam != "N" else 0, p.crest.is_valid(), p.past, p.walls.size(), p.foot, p.skin]
	return o

## How much of a ridge there is over the house, in metres, and at how many ends it bends round a corner.
func _ridge_length() -> Vector2:
	var o := Vector2.ZERO
	for p in Build.parts:
		if p.crest.is_valid(): o += Vector2(p.K.dx * 2.0, int(p.bends & 1 > 0) + int(p.bends & 2 > 0))
		if p.K.corner == 2: for q: Array in p.lean.more: if q[0] == Fit.crest_shape(p.K, p.id, Looks.turf(p.k, p.v)): o.x += 2.0
	return o

func _borne() -> void:
	Build.clear()
	build("smithy")
	rows = rows.filter(func(r: Row) -> bool: return not (r.k == "roofT" and r.at.z == 0.0 and r.at.x in [-3.0, -1.0]))
	stand_all()
	var post := the("post", -4, W, -1)
	if not want(post != null and post.K0.cut != null and post.K.s[1].y < 2.1, "a post under the slope of the high roof ends there"): return
	var L: Array[Build.Piece] = []
	for x: int in [-3, -1]: for s: int in [-1, 1]: L.append(Build.place("beam", O.x + x, O.y + W * 2, O.z + s, 0.0))
	want(not null in L and post.K0.cut == null, "a beam laid on its head: it is whole at once")
	want(L[0].lie[3] == Timbers.GOES_ON, "   and the beam goes on into it")
	Builder._deeds.clear()
	Builder.take_away(L[0])
	want(post.K0.cut != null, "   the beam gone, it ends under the slope as before")
	Builder.undo()
	want(post.K0.cut == null, "   and Z")
	for x: int in [-3, -1]: for s: int in [-1, 1]: Build.place("roofS", O.x + x, O.y + W * 2, O.z + 0.5 * s, 0.0 if s > 0 else PI, 0, null, 1)
	var otherwise := func() -> int: return Build.parts.filter(func(p: Build.Piece) -> bool: return Timbers.knows(p.k) and Timbers.lie(p) != p.lie).size()
	want(otherwise.call() == 0, "   %d timbers lie otherwise than they should" % otherwise.call())

## How many metres of plank there are round the openings in his floors.
func _rims() -> float:
	var o := 0.0
	Build._see_openings(true)
	var m := Shades.mesh("wellRim")
	for p in Build.parts: for q: Array in p.lean.more if p.lean else []: if q[0] == m: o += (q[1] as Transform3D).basis.x.length() * 2.0
	return snappedf(o, 0.01)

func _opening() -> void:
	Build.clear()
	rows = []
	flat(0.0, 14.0, 0.25)
	floors("floor", -4, 4, -4, 4)
	room("wall", -4, 4, -4, 4)
	floors("floor", -4, 4, -4, 4, W, [Vector2i(1, 1), Vector2i(1, -1)])
	stand_all()
	want(_rims() == 0.0, "an opening without a stair has no frame: %.2f m" % _rims())
	var s := Build.place("stair", O.x + 1, O.y, O.z - 0.8, 0.0)
	var frames := 0
	while (not Build._by_stairs.is_empty() or not Build._openings.is_empty()) and frames < 60:
		await step(1)
		frames += 1
	want(frames > 0 and frames < 30, "a stair laid in it: its frame is there %d frames later" % frames)
	want(absf(_rims() - 12.0 - 8.0 * Dress.RIM) < 0.1, "a stair laid in it: %.2f m of plank round two metres by four" % _rims())
	var kept: Array = JSON.parse_string(JSON.stringify(Build.save()))
	Build.take(s)
	want(_rims() == 0.0, "   none when it is taken: %.2f" % _rims())
	Build.clear()
	Build.load_saved(kept)
	await step(4)
	want(absf(_rims() - 12.0 - 8.0 * Dress.RIM) < 0.1, "   out of a save: %.2f" % _rims())
	var f := the("floor", -1, W, 1)
	Build.take(f)
	want(absf(_rims() - 16.0 - 11.0 * Dress.RIM) < 0.3, "   a floor beside it taken, the frame goes round the larger one: %.2f" % _rims())
	_porch(2.8)
	want(_rims() == 0.0, "the edge of a porch that a stair goes up to has none: %.2f" % _rims())
	Build.clear()
	build("tower")
	stand_all()
	want(_rims() > 6.0, "in a round tower: %.2f m" % _rims())
	Build.clear()
	rows = []
	flat(0.0, 14.0, 0.25)
	room("wall", -4, 4, -2, 2)
	P("beam", 1, W, -1, H)
	P("beam", 1, W, 1, H)
	roof_x("roof", -4, 4, -2, 2, W)
	stand_all()
	var b := the("beam", 1, W, 1)
	var end := func() -> float: return maxf(absf((b.X * Vector3(b.lie[1], 0, 0)).z - O.z), absf((b.X * Vector3(b.lie[2], 0, 0)).z - O.z))
	var was: float = end.call()
	var w := the("wall", 1, 0, 2)
	Build.push(w, 1)
	want(absf(end.call() - 2.26) < 0.02, "a beam over a wall pushed out goes on into it: %.2f from the middle, before %.2f" % [end.call(), was])
	Build.push(w, 1)
	want(absf(end.call() - 2.14) < 0.02, "   pushed two notches it ends in the plate over the opening: %.2f" % end.call())
	Build.push(w, -1)
	Build.push(w, -1)
	want(absf(end.call() - was) < 0.001, "   and is as it was when the wall is back: %.2f" % end.call())

func _wings(four: bool) -> void:
	Build.clear()
	rows = []
	flat(0.0, 14.0, 0.25)
	room("wall", -6, 6, -2, 2)
	for z: int in [3, 5]: for x: int in [-2, 2]: for s: int in ([-1, 1] if four else [1]): P("wall", x, 0, z * s, H)
	for z: int in [-1, 1]: for x: int in [-5, -3, 3, 5]: P("roof", x, W, z, 0.0 if z > 0 else PI)
	P("roofI", 1, W, 1, 0.0)
	P("roofI", -1, W, 1, -H)
	for z: int in [3, 5]: for x: int in [-1, 1]: P("roof", x, W, z, H * x)
	if four:
		P("roofI", 1, W, -1, H)
		P("roofI", -1, W, -1, PI)
		for z: int in [-3, -5]: for x: int in [-1, 1]: P("roof", x, W, z, H * x)
	else: for x: int in [-1, 1]: P("roof", x, W, -1, PI)
	stand_all()

func _turns() -> void:
	for turf: bool in [false, true]:
		Build.clear()
		build("farm")
		if not turf: for r in rows: if r.k.begins_with("roofT"): r.k = "roof" + r.k.substr(5)
		stand_all()
		var inner := 0
		var over := 0.0
		for p in Build.parts:
			inner += int(p.K.corner == 2)
			if p.K.fam == "R" and p.K.corner == 0 and Fit._pitch(p.k) > 0.8: over += p.K.dx
		var r := _ridge_length()
		want(inner == 1 and r.y == 2.0 and Build.parts.filter(func(p: Build.Piece) -> bool: return p.K.corner == 1 and p.bends > 0).size() == 1, "%s round a corner: %.0f m of ridge, bent at %.0f ends" % ["turf" if turf else "straw", r.x, r.y])
		var was := r
		var kept: Array = JSON.parse_string(JSON.stringify(Build.save()))
		Build.clear()
		Build.load_saved(kept)
		await step(4)
		want(_ridge_length() == was, "   and so out of a save: %s" % _ridge_length())
		for p in Build.parts: if p.K.corner == 1 and p.bends > 0:
			Build.take(p)
			break
		r = _ridge_length()
		want(r == Vector2(was.x, 0.0), "   the outer corner taken: %.0f m, bent nowhere" % r.x)
	for four: bool in [false, true]:
		_wings(four)
		var r := _ridge_length()
		want(r == Vector2(24 if four else 18, 0), "%s wings: %.0f m of ridge" % ["four" if four else "three", r.x])
	for v: int in 2:
		Build.clear()
		rows = []
		flat(0.0, 14.0, 0.25)
		floors("floorP", -2, 2, -2, 2)
		room("daub", -2, 2, -2, 2)
		for q: Array in [[-1, 1, -H], [1, 1, 0.0], [1, -1, H], [-1, -1, PI]]: P("roofTO" if v else "roofO", q[0], W, q[1], q[2])
		P("hearth", 0, 0, 0)
		stand_all()
		var f: Build.Piece = Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "hearth")[0]
		Hearths.now()
		var m := Shades.in_sod("smokeHat") if v else Shades.mesh("smokeHat")
		want(f.lean.more.any(func(q: Array) -> bool: return q[0] == m), "a pointed roof, %s: a hat over the fire" % ("turf" if v else "straw"))
	for k: String in ["logBig", "logs"]:
		for by: int in [1, 2, -1]:
			Build.clear()
			rows = []
			flat(0.0, 14.0, 0.25)
			room(k, -4, 4, -2, 2)
			stand_all()
			var p := the(k, 3, 0, 2)
			var side := the(k, 4, 0, 1)
			var out := side.mesh.get_aabb().size.x
			for i in absi(by): Build.push(p, signi(by))
			var far := side.mesh.get_aabb().size.x - out
			if by > 0: want(p.bay.knot_right and absf(far - 0.3 * by) < 0.03 and p.mesh.get_aabb().end.x > 1.2 and p.mesh.get_aabb().position.x > -1.1, "%s pushed out %d: the logs round the corner run on %.2f and cross its own" % [k, by, far])
			else: want(not p.bay.knot_right and absf(far) < 0.03, "%s pushed in: they do not" % k)
			for i in absi(by): Build.push(p, -signi(by))
			want(absf(side.mesh.get_aabb().size.x - out) < 0.001, "   and are as they were when it is back")

func _near() -> void:
	for name_: String in str(main.args.get("only", "loft,tower")).split(","):
		var T: Node = load("res://tests/tries_plans.gd").new()
		T.main = main
		T.build(name_)
		T.stand_all()
		await step(4)
		var n := 0
		var bad := 0
		for p: Build.Piece in Build.parts.duplicate():
			if p.K.thing != "": continue
			n += 1
			if n % 10 == 0: await step()
			Build.take(p)
			for i in 2:
				var q := p if i == 0 else Build.place(p.k, p.x, p.y, p.z, p.a, p.open, p.K0.cut, p.v, p.out)
				if q == null: continue
				var was := _all_as_it_is()
				Build.asks_all = true
				Build._round(q)
				Build.asks_all = false
				var now := _all_as_it_is()
				for id: int in now:
					if was[id] == now[id]: continue
					bad += 1
					if bad < 9: say("     %s %s at %s: %s at %s, so far off, is otherwise" % ["taken" if i == 0 else "laid", p.k, (p.at - O).snapped(Vector3.ONE * 0.1), Build._by_id[id].k, (Build._by_id[id].at - p.at).snapped(Vector3.ONE * 0.1)])
		want(bad == 0, "%s: %d pieces taken and laid again, nothing beside them forgotten" % [name_, n])
		Build.clear()
		T.free()
