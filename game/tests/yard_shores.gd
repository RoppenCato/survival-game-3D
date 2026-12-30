extends Bot
## The yard on every shore (Robin, 2026-12-30: "The shipyard was kinda tricky to place on the ground. It needs to adapt and be easier").
##   LIGHT=1 T=120 GODOT="--fixed-fps 60 --headless" sh tools/run.sh bot=yard_shores only=survey,twenty most=110        W=3440 H=1440 ... only=look at=0,5,9 out=C:/folder   pictures of some of the twenty
## survey: all along the big island's coast he looks at the beach: how often the slip finds a place, why not, how long the finding takes, and how it was before. twenty: twenty shores, his own under
## Brynjasmark first: laid as he does it, her steps built with E, and she runs down and floats.

const TWENTY := 20

func play() -> void:
	Play.trial = true
	for p in str(main.args.get("only", "survey,twenty")).split(","):
		Play.chapter_one()
		Play.settle()
		Ship.it._afloat()
		await secs(0.4)
		say("== " + p)
		await call("_" + p)

## Points along the water's edge of an island, about every `step` metres.
func _edge(l: Dictionary, step := 6.0) -> Array:
	var o := []
	var n := int(TAU * float(l.r) / step)
	for i in n:
		var a := i * TAU / n
		for r in range(int(l.r) + 200, 20, -2):
			var q := Vector2(l.cx + sin(a) * r, l.cz + cos(a) * r)
			if Land.height(q.x, q.y) > 0.0:
				o.append(q)
				break
	return o

## As it was judged until 2026-12-30.
func _was(g: Dictionary) -> String:
	var c := Land.coast(g.x, g.z)
	if c < 3.6 or c > 13.0: return "She must lie on a beach"
	var o := Shipyard.down(g.x, g.z)
	if absf(Land.height(g.x + o.x * 4.0, g.z + o.y * 4.0) - Land.height(g.x - o.x * 4.0, g.z - o.y * 4.0)) > 2.4: return "Too steep"
	if Village.place_at(g.x, g.z, 60): return "That is their beach"
	var w: Variant = Shipyard.water(g.x, g.z, o)
	if w == null or Vector2(w.x - g.x, w.y - g.z).length() > 33.0: return "No depth of water out there"
	for r in range(-6, 20, 2):
		var q := Vector2(g.x, g.z) + o * r
		for t: Array in Things.near(q.x, q.y): if Vector2(t[0], t[1]).distance_to(q) < t[2] + 1.3: return "Something is in the way"
	return ""

func _survey() -> void:
	for i: int in ([1] if not main.args.has("isles") else [1, 0, 2, 3, 4, 5, 10]):
		var was := {}
		var now := {}
		var most := 0
		var all := 0
		var n := 0
		for e: Vector2 in _edge(Ch1._land(i)):
			var o := Shipyard.down(e.x, e.y, 6.0)
			for far: float in [2.0, 6.0, 10.0, 15.0]:      # he looks at the water's edge, the middle of the beach, its upper end, the grass
				var at := e - o * far
				n += 1
				var a := {"k": "slip", "x": at.x, "z": at.y, "y": 0.0, "a": 0.0}
				var w := _was(a)
				was[w] = was.get(w, 0) + 1
				var t := Time.get_ticks_usec()
				Shipyard.settle(a)
				t = Time.get_ticks_usec() - t
				most = maxi(most, t)
				all += t
				var no := TheirGround.why(a.x, a.z)
				if no == "": no = Shipyard.refuse(a)
				else: no = "THEIRS " + no
				now[no] = now.get(no, 0) + 1
				if main.args.has("where") and no != "" and not no.begins_with("THEIRS") and far == 6.0: say("   %.0f, %.0f: %s" % [e.x, e.y, no])
			if n % 40 == 0: await step()
		say("isle %d, %d looks: before %d%%, now %d%%" % [i, n, was.get("", 0) * 100 / n, now.get("", 0) * 100 / n])
		say("   before: %s" % was)
		say("   now: %s" % now)
		say("   the finding takes %.2f ms, at most %.1f" % [all / 1000.0 / n, most / 1000.0])

## Twenty shores: the beach below Brynjasmark, west of it, first; then round the big island and the others.
func shores() -> Array:
	var o := []
	for want_: Array in [[1, Vector2(318, 86)], [1, Vector2(300, 140)]]:
		var best := Vector2.ZERO
		for e: Vector2 in _edge(Ch1._land(want_[0]), 3.0): if best == Vector2.ZERO or e.distance_to(want_[1]) < best.distance_to(want_[1]): best = e
		o.append(best)
	for i: int in [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 2, 3, 4, 5, 10]:
		var E := _edge(Ch1._land(i))
		o.append(E[(o.size() * 37 + 11) % E.size()])
	return o

func _twenty() -> void:
	var L := shores()
	var from := int(main.args.get("from", "0"))
	for i in range(from, mini(L.size(), int(main.args.get("to", "20")))): await _one(i, L[i])

## By his own hand: the piece chosen on the board, the pointer on the beach, the green shape of it, a click; pictures of it and of the yard as it stands.
func _look() -> void:
	var L := shores()
	for n in str(main.args.get("at", "0")).split(","):
		var e: Vector2 = L[int(n)]
		Build.clear()
		var o := Shipyard.down(e.x, e.y, 6.0)
		var side := Vector2(-o.y, o.x)
		await tp(e.x - o.x * 10.0 + side.x * 9.0, e.y - o.y * 10.0 + side.y * 9.0, e.x, e.y)
		Camp.open_up()
		Play.S.seen.builds = 1
		for k in ["l_ship", "l_sail"]: Play.S.held[k] = 1
		for k: String in Build.KIND.slip.c: Play.give(k, int(Build.KIND.slip.c[k]), true)
		if not main.hands.build: tap(KEY_B)
		await step(4)
		Builder.choose("slip")
		main.view.yaw = atan2(e.x - h().p.x, e.y - h().p.z)
		main.view.pitch = 0.34
		main.view.want = 7.0
		main.view.pitch = 0.55 if main.args.has("steep") else 0.30
		await secs(1.2)
		var g: Variant = Builder.ghost
		say("shore %s: %s, %s %s" % [n, g.at() if g else "nothing", Builder.state, Builder.why])
		await pic("hand_%s" % n)
		click()
		await step(20)
		tap(KEY_B)
		await step(4)
		var y: Build.Piece = Shipyard.first()
		if y == null: continue
		say("   laid at %s, %.0f degrees, its longest post %.1f" % [y.at, rad_to_deg(y.a), Shipyard._deepest(y)])
		await _views(y, "yard_%s" % n)

## He goes up on the slipway from its landward end and down to its foot, and falls off nowhere on the way; the board of the yard and the ship on the stocks are both within his reach.
func _walk() -> void:
	for n in str(main.args.get("at", "0,4,7")).split(","):
		var e: Vector2 = shores()[int(n)]
		Build.clear()
		for r in Fleet.list().duplicate(): Fleet.forget(r)
		for k in ["l_ship", "l_sail"]: Play.S.held[k] = 1
		var o := Shipyard.down(e.x, e.y, 6.0)
		var g := {"k": "slip", "x": e.x - o.x * 6.0, "z": e.y - o.y * 6.0, "y": 0.0, "a": 0.0}
		Shipyard.settle(g)
		var y := Build.place("slip", g.x, g.y, g.z, g.a)
		var W := Shipyard.ways(y)
		var from := W * Vector3(0, 0, -6.2)
		var to := W * Vector3(0, 0, 3.8)
		await tp(from.x, from.z, to.x, to.z)
		await secs(0.4)
		await go(to.x, to.z, 0.5, 8.0)
		var top := (W * Vector3(0, 0.33, 3.8)).y
		want(absf(h().p.y - top) < 0.35, "shore %s: he stands at the slipway's foot, %.1f over the ground (%.2f, it is %.2f)" % [n, top - Land.height(h().p.x, h().p.z), h().p.y, top])
		var d := Shipyard.desk(y)
		await tp(d.x + cos(y.a) * -0.9, d.z - sin(y.a) * -0.9, d.x, d.z)
		await until(func(): return label().begins_with("The yard"), 1.0)
		want(label().begins_with("The yard"), "   and at the lean-to the board is his to open: " + label())

## The map with the quest of the ship, as Robin had it: his stone and his yard on the west coast of the big island. Before the yard stands, and after.
func _map() -> void:
	var e: Vector2 = shores()[0]
	var o := Shipyard.down(e.x, e.y, 6.0)
	Build.clear()
	Play.S.season = "autumn"
	for q: String in ["quest.aslak.brother", "quest.aslak.craft", "quest.village.blot", "quest.home"]: Play.S.quests[q] = {"s": "done", "shown": [], "day": 3}
	Play.S.quests["quest.aslak.boat"] = {"s": "open", "shown": [], "day": 4}
	for k: String in ["learnt:ship", "learnt:sail", "seen:brynjasmark", "claimed"]: Play.S.did[k] = 1
	for k: String in ["l_ship", "l_sail"]: Play.S.held[k] = 1
	Play.S.c1.aslak = 3
	Play.S.track = ["quest.aslak.boat"]
	UiChart.see_all()
	Build.place("claim3", e.x - o.x * 18.0, Land.height(e.x - o.x * 18.0, e.y - o.y * 18.0), e.y - o.y * 18.0, 0.0)
	await tp(e.x - o.x * 15.0, e.y - o.y * 15.0, e.x, e.y)
	for part: String in ["before", "after"]:
		if part == "after":
			var g := {"k": "slip", "x": e.x - o.x * 7.0, "z": e.y - o.y * 7.0, "y": 0.0, "a": 0.0}
			Shipyard.settle(g)
			Build.place("slip", g.x, g.y, g.z, g.a)
		await secs(3.0)
		var at: Variant = Whither._spot("yard" if part == "after" else "beach")
		say("%s: it leads to %s, he stands at %.0f, %.0f" % [part, at, h().p.x, h().p.z])
		UI.open("map")
		await secs(1.5)
		await pic("map_" + part)
		UI.shut(true)

## She on the stocks at each of her steps, and the run down to the sea, in pictures: from beside.
func _launch() -> void:
	for n in str(main.args.get("at", "0")).split(","):
		var e: Vector2 = shores()[int(n)]
		Build.clear()
		for r in Fleet.list().duplicate(): Fleet.forget(r)
		Ship.it._afloat()
		for k in ["l_ship", "l_sail"]: Play.S.held[k] = 1
		var o := Shipyard.down(e.x, e.y, 6.0)
		var g := {"k": "slip", "x": e.x - o.x * 7.0, "z": e.y - o.y * 7.0, "y": 0.0, "a": 0.0}
		Shipyard.settle(g)
		var y := Build.place("slip", g.x, g.y, g.z, g.a)
		for p in Build.parts: p.pop = 1.0
		var r := Shipyard.choose(y, "faering")
		var out_ := Shipyard.out(y)
		var side := Vector2(-out_.y, out_.x)
		var at: Vector2 = Vector2(y.x, y.z) + side * 12.0 + out_ * 5.0
		await tp(at.x, at.y, y.x + out_.x * 4.0, y.z + out_.y * 4.0)
		var see := func(name_: String) -> void:
			main.view.yaw = atan2(y.x + out_.x * 4.0 - h().p.x, y.z + out_.y * 4.0 - h().p.z)
			main.view.pitch = 0.16
			main.view.want = 6.0
			await pic(name_)
		for laid: int in [2, 4, 6]:
			r.laid = laid
			Shipyard.it.show_all()
			await secs(1.0)
			await see.call("stocks_%s_%d" % [n, laid])
		Shipyard.done(r)
		for i in 7:
			await secs(0.7)
			await see.call("run_%s_%d" % [n, i])

## Ctrl and the wheel: the yard higher and lower than it would lie of itself, and she launched from it all the same.
func _lift() -> void:
	for n in str(main.args.get("at", "0,2")).split(","):
		var e: Vector2 = shores()[int(n)]
		Build.clear()
		for r in Fleet.list().duplicate(): Fleet.forget(r)
		Ship.it._afloat()
		var o := Shipyard.down(e.x, e.y, 6.0)
		var side := Vector2(-o.y, o.x)
		await tp(e.x - o.x * 10.0 + side.x * 9.0, e.y - o.y * 10.0 + side.y * 9.0, e.x, e.y)
		Camp.open_up()
		Play.S.seen.builds = 1
		for k in ["l_ship", "l_sail"]: Play.S.held[k] = 1
		for k: String in Build.KIND.slip.c: Play.give(k, int(Build.KIND.slip.c[k]), true)
		if not main.hands.build: tap(KEY_B)
		await step(4)
		Builder.choose("slip")
		main.view.yaw = atan2(e.x - h().p.x, e.y - h().p.z)
		main.view.pitch = 0.30
		await secs(1.0)
		if not want(Builder.ghost != null and Builder.why == "", "shore %s: it is in his hand: %s" % [n, Builder.why]): continue
		var y0: float = Builder.ghost.y
		Snap.lift = 0.8
		await step(3)
		want(absf(Builder.ghost.y - y0 - 0.8) < 0.02 and Builder.why == "", "   0.8 m higher: %.2f, '%s'" % [Builder.ghost.y - y0, Builder.why])
		Snap.lift = -0.3
		await step(3)
		say("   0.3 m lower: %.2f, '%s'" % [Builder.ghost.y - y0, Builder.why])
		Snap.lift = 0.8
		await step(3)
		click()
		await step(10)
		tap(KEY_B)
		var y: Build.Piece = Shipyard.first()
		if not want(y != null and absf(y.y - y0 - 0.8) < 0.05, "   and laid so, its longest post %.1f" % (Shipyard._deepest(y) if y else 0.0)): continue
		Shipyard.choose(y, "faering")
		var c := Shipyard.whole(Fleet.at_yard(y))
		for k: String in c: Play.give(k, int(c[k]), true)
		want(await shipwright(), "   she is built and floats")

## Seen from beside, from the land and from the water.
func _views(y: Build.Piece, name_: String) -> void:
	var o := Shipyard.out(y)
	var side := Vector2(-o.y, o.x)
	for q: Array in [["a", side * 11.0 + o * 5.0, 0.16, 7.0], ["b", side * -11.0 - o * 4.0, 0.22, 7.0]]:
		var p: Vector2 = Vector2(y.x, y.z) + q[1]
		await tp(p.x, p.y, y.x, y.z)
		main.view.yaw = atan2(y.x - h().p.x, y.z - h().p.z)
		main.view.pitch = q[2]
		main.view.want = q[3]
		await secs(1.0)
		await pic("%s_%s" % [name_, q[0]])

## The boards: Old Aslak's shelves before the craft is learnt, after it, after the sea and after a greater ship; the yard's board with nothing bought, and with all of it.
func _boards() -> void:
	Build.clear()
	Ch1.c().aslak = 3
	var see := func(name_: String, panel: String, y: Build.Piece = null) -> void:
		if panel == "store": AslaksStore.open("Take it. Hogni would have asked for more.")
		else: UI.open("ship", y.id)
		await secs(0.8)
		await pic(name_)
		UI.shut(true)
		await secs(0.3)
	for k in ["l_ship", "l_sail"]: Play.S.held.erase(k)
	await see.call("store0", "store")
	Play.S.held.l_ship = 1
	Play.S.held.l_sail = 1
	for k in ["leather", "sinew", "wolfPelt", "sailcloth", "wood", "tar", "timber", "silver"]: Play.give(k, 20, true)
	await see.call("store1", "store")
	Play.S.did.sailed = 1
	await see.call("store2", "store")
	var L := shores()
	var o := Shipyard.down(L[0].x, L[0].y, 6.0)
	var g := {"k": "slip", "x": L[0].x - o.x * 7.0, "z": L[0].y - o.y * 7.0, "y": 0.0, "a": 0.0}
	Shipyard.settle(g)
	var y := Build.place("slip", g.x, g.y, g.z, g.a)
	await tp(g.x - o.x * 7.0, g.z - o.y * 7.0, g.x, g.z)
	await secs(0.5)
	await see.call("yard0", "ship", y)
	Shipyard.choose(y, "faering")
	Fleet.at_yard(y).laid = 2
	Shipyard.it.show_all()
	await see.call("yard1", "ship", y)
	for x: Dictionary in Keels.EXTRA: Play.S.held[x.id] = 1
	Play.S.did["talk:rane:yard"] = 1
	Play.S.held.rivet = 1
	await see.call("yard2", "ship", y)
	Play.S.did["launched:great"] = 1
	for x: Dictionary in Keels.EXTRA: Play.S.held.erase(x.id)
	for x: Dictionary in Keels.EXTRA.slice(0, 12): Play.S.held[x.id] = 1
	await see.call("store3", "store")

func _one(i: int, e: Vector2) -> void:
	await tp(e.x - Shipyard.down(e.x, e.y, 6.0).x * 12.0, e.y - Shipyard.down(e.x, e.y, 6.0).y * 12.0, e.x, e.y)
	await secs(0.5)
	Build.clear()
	for r in Fleet.list().duplicate(): Fleet.forget(r)
	Ship.it._afloat()
	Shipyard.it.show_all()
	for k in ["l_ship", "l_sail"]: Play.S.held[k] = 1
	var o := Shipyard.down(e.x, e.y, 6.0)
	var g := {"k": "slip", "x": e.x - o.x * 7.0, "z": e.y - o.y * 7.0, "y": 0.0, "a": 0.0}
	Shipyard.settle(g)
	var why := TheirGround.why(g.x, g.z)
	if why == "": why = Shipyard.refuse(g)
	if why:
		say("   shore %d at %.0f, %.0f: %s" % [i, e.x, e.y, why])
		return
	var deep := 0.0
	for q: Array in Shipyard.legs(g): deep = maxf(deep, q[1].y - q[0].y)
	var y := Build.place("slip", g.x, g.y, g.z, g.a)
	Shipyard.choose(y, "faering")
	for k: String in Shipyard.whole(Fleet.at_yard(y)): Play.give(k, int(Shipyard.whole(Fleet.at_yard(y))[k]), true)
	var r: Dictionary = Fleet.at_yard(y)
	if not want(await shipwright(), "shore %d at %.0f, %.0f, %.1f m from where he looked, its longest post %.1f: she is built" % [i, g.x, g.z, Vector2(g.x, g.z).distance_to(Vector2(e.x - o.x * 7.0, e.y - o.y * 7.0)), deep]): return
	await secs(1.0)
	var c := Ship.craft(int(r.id))
	want(c != null and c.on < 0.01, "   and floats")

## Why nothing will do at a shore: what stands round it.
func _around() -> void:
	var e := shores()[int(main.args.get("n", "1"))] as Vector2
	var o := Shipyard.down(e.x, e.y, 6.0)
	for d: float in [2.0, 5.0, 8.0]:
		for s: float in [-9.0, -6.0, -3.0, 0.0, 3.0, 6.0, 9.0]:
			var q := e - o * d + Vector2(-o.y, o.x) * s
			var g := {"k": "slip", "x": q.x, "z": q.y, "a": atan2(o.x, o.y)}
			g.y = Shipyard.stands_at(g)
			say("%.0f up, %.0f along: ground '%s', out '%s', deepest %.1f" % [d, s, Shipyard._ground(g), Shipyard.way_out(g, "faering"), Shipyard._deepest(g)])
	for z in range(-12, 13, 4): for x in range(-12, 13, 4): for q: Array in Things.near(e.x + x, e.y + z): say("thing %s" % [q.slice(0, 6)])

## How the shore rises at each place: the ground from 10 m out to 20 m in.
func _profile() -> void:
	for e: Vector2 in _edge(Ch1._land(1), 24.0):
		var o := Shipyard.down(e.x, e.y, 6.0)
		var g := {"k": "slip", "x": e.x - o.x * 6.0, "z": e.y - o.y * 6.0, "y": 0.0, "a": 0.0}
		Shipyard.settle(g)
		var L := range(-10, 22, 2).map(func(r: int) -> String: return "%.1f" % Land.height(e.x - o.x * r, e.y - o.y * r))
		say("%4.0f %4.0f  %-28s %s   coast 10 m in %.1f" % [e.x, e.y, Shipyard.refuse(g), " ".join(L), Land.coast(e.x - o.x * 10, e.y - o.y * 10)])

func _why() -> void:
	for e: Vector2 in [Vector2(396, -121), Vector2(721, 274), Vector2(946, 86), Vector2(806, -147), Vector2(671, 538)]:
		var o := Shipyard.down(e.x, e.y, 6.0)
		for far: float in [2.0, 6.0, 10.0]:
			var g := {"k": "slip", "x": e.x - o.x * far, "z": e.y - o.y * far, "y": 0.0, "a": 0.0}
			var L := Shipyard.edge(Vector2(g.x, g.z))
			say("%s far %.0f: edge %s h %.2f coast %.1f" % [e, far, L, Land.height(g.x, g.z), Land.coast(g.x, g.z)])
			Shipyard.settle(g)
			say("    -> %s : %s, theirs %s" % [g, Shipyard.refuse(g), TheirGround.why(g.x, g.z)])
			for z in 3: for q: Array in Things.near(g.x + z * 3 - 3, g.z): if Vector2(q[0] - g.x, q[1] - g.z).length() < 7.0: say("        thing %s" % [q.slice(0, 6)])

func _steep() -> void:
	var n := {}
	for e: Vector2 in _edge(Ch1._land(1)):
		var o := Shipyard.down(e.x, e.y, 6.0)
		var g := {"k": "slip", "x": e.x - o.x * 5.0, "z": e.y - o.y * 5.0, "y": 0.0, "a": 0.0}
		Shipyard.settle(g)
		var why := Shipyard.refuse(g)
		var rise := Land.height(e.x - o.x * 8, e.y - o.y * 8)
		var k := "%s rise %d" % ["steep" if why == "Too steep" else "ok" if why == "" else "else", clampi(int(rise), 0, 9)]
		n[k] = n.get(k, 0) + 1
		if why == "Too steep" and rise < 5.0:
			var S := Shipyard.shed(g)
			var d := 0.0
			for q: Vector2 in Shipyard.SHED_POSTS: d = maxf(d, S.origin.y - Land.height((S * Vector3(q.x, 0, q.y)).x, (S * Vector3(q.x, 0, q.y)).z))
			say("%s rise %.1f deepest %.1f shed %.1f" % [e, rise, Shipyard._deepest(g), d])
	var L := n.keys()
	L.sort()
	for k: String in L: say("%s: %d" % [k, n[k]])
