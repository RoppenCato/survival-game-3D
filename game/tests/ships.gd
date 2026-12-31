extends Bot
## The yard and the ships by their rules:   sh tools/run.sh bot=ships only=build,pier,sail,ground,deck,crew,fleet,old,ice,free most=300 [kinds=faering,karve] out=C:/folder
## build: every ship from nothing on three shores, each step with E, what it takes paid to the last piece, and she floats. pier: the same at a pier's end. sail: what each makes alone and
## with all hands, and how she turns. dusk: when the wind has lain down she still gets him home. ground: run on the sand from many sides, she always comes off. deck: he walks the whole of her and never falls through. crew: they come aboard, row,
## and step ashore. fleet: several ships, left, saved, loaded, called, wrecked and never lost. old: a save from before the yard. ice: frozen in. free: the building ground's yard.

const PARTS := ["build", "pier", "sail", "dusk", "ground", "deck", "crew", "fleet", "old", "ice"]

static var _leg := ""
static var _done := {}
static var _kept := {}

func play() -> void:
	var parts: PackedStringArray = main.args.get("only", ",".join(PARTS)).split(",")
	if _leg:
		Play.trial = false
		var l := _leg
		_leg = ""
		await call("_%s_after" % l)
	for p in parts:
		if _done.has(p): continue
		_done[p] = 1
		say("== " + p)
		await _afresh()
		await call("_" + p)
		if _leg: return

func _afresh() -> void:
	UI.shut()
	Hull._way = null
	if Ship.it: Ship.crew([])
	Build.clear()
	Play.chapter_one()
	Play.settle()
	Ship.it._afloat()
	Shipyard.it.show_all()
	h().fixed = null
	h().down = false
	h().one = {}
	Play.S.day.t = 11.0
	Play.S.c1.sailed = 1
	for k in ["l_ship", "l_sail", "rivet"]: Play.S.held[k] = 1
	await secs(0.3)

func kinds() -> Array:
	return Array(main.args.kinds.split(",")) if main.args.has("kinds") else Keels.ORDER

## The first beach round there, from that side of the island on, where such a ship can be built.
func beach(from: float, kind: String) -> Variant:
	for i in 120:
		for r in range(60, 330, 4):
			var x := 378.0 + sin(from + i * 0.052) * r
			var z := 107.0 + cos(from + i * 0.052) * r
			var c := Land.coast(x, z)
			if c < 3.0 or c > 9.0 or Land.height(x, z) < 0.2: continue
			var g := {"k": "slip", "x": x, "z": z, "y": 0.0, "a": 0.0}
			Ship.settle(g)
			if TheirGround.why(g.x, g.z) == "" and Ship.refuse(g) == "" and Shipyard.no_room(g, kind) == "": return Build.place("slip", g.x, g.y, g.z, g.a)
	return null

func _give_all(kind: String, fit := "none") -> void:
	for i in Play.S.slots.size(): Play.S.slots[i] = null
	var c := Shipyard.whole({"kind": kind, "fit": fit})
	for k: String in c: Play.give(k, int(c[k]), true)

var _dips := 9.0                ## how close her keel came to the slipway as she ran down, and
var _note := ""
var _under := ""
var _jump := 0.0                ## how much she turned in one frame
var _last := Basis()

func step(n := 1) -> void:
	for i in n:
		await super.step(1)
		var G: Dictionary = Shipyard.it._going if Shipyard.it else {}
		if G.is_empty() or G.pier: continue
		var T: Transform3D = G.body.transform
		for j in 41:
			var z: float = G.body.M.L * (j / 40.0 - 0.5) * 0.9
			var k := T * Vector3(0, Keels.side(G.body.M, z)[4], z)
			var got := k.y - Shipyard._bed(G.ways, k.x, k.z, 0.0)
			if got < _dips:
				_dips = got
				var W: Transform3D = G.ways
				if got < -0.05: _under = "t %.2f z %.2f/%.2f y %.2f land %.2f along %.2f pitch %.3f org %.2f" % [G.t, z, G.body.M.L, k.y, Land.height(k.x, k.z), Vector2(k.x - W.origin.x, k.z - W.origin.z).length(), T.basis.get_euler().x, T.origin.y]
		var turned := rad_to_deg(T.basis.z.angle_to(_last.z))
		if G.t > 0.1 and turned > _jump:
			_jump = turned
			_note = "turned at %.2f s, pitch %.3f, was %.3f, ends %s, along %.2f" % [G.t, T.basis.get_euler().x, _last.get_euler().x, G.ends, Vector2(T.origin.x - G.ways.origin.x, T.origin.z - G.ways.origin.z).length()]
		_last = T.basis

## The most air there is under her keel where nothing holds it: no roller, no ground, no block within a pace and a half.
func _hangs(y: Build.Piece, kind: String, S: Transform3D) -> float:
	var s: Shipyard.Stand = null
	for q in Shipyard.it.stands: if q.y == y: s = q
	if s == null: return 99.0
	var most := 0.0
	for u: float in [-0.36, -0.27, -0.18, -0.09, 0.0, 0.09, 0.18, 0.27, 0.36]:
		var z: float = Keels.marks(kind).L * u
		var k := S * Vector3(0, Keels.side(Keels.marks(kind), z)[4], z)
		if s.blocks.any(func(b: Array) -> bool: return b[1].distance_to(k) < 1.6): continue
		most = maxf(most, k.y - Shipyard._bed(Shipyard.ways(y), k.x, k.z, 0.0))
	return most

func _built(y: Build.Piece, kind: String, fit := "none") -> bool:
	_dips = 9.0
	_jump = 0.0
	_under = ""
	var S := Shipyard.pose(y, kind)
	if not Shipyard.by_pier(y):
		var at := 9.0
		for q: Array in Keels.marks(kind).side: if absf(q[0]) < Keels.marks(kind).L * 0.42: at = minf(at, (S * Vector3(0, q[5], q[0])).y - Shipyard._bed(Shipyard.ways(y), (S * Vector3(0, 0, q[0])).x, (S * Vector3(0, 0, q[0])).z, 0.0))
		want(at > 0.0, "%s: she stands on the slipway, not in it: %.2f m over it" % [kind, at])
	Shipyard.choose(y, kind, {}, "", fit)
	if not Shipyard.by_pier(y):
		await secs(0.2)
		var loose := _hangs(y, kind, S)
		want(loose < 0.3, "%s: something is under her keel all along: at most %.2f m of air" % [kind, loose])
	_give_all(kind, fit)
	var r: Dictionary = Fleet.at_yard(y)
	if not want(await shipwright(), "%s is built" % Keels.KIND[kind].n): return false
	await secs(0.5)
	var c := Ship.craft(int(r.id))
	if not want(c != null, "and floats"): return false
	if not Shipyard.by_pier(y): want(_dips > -0.06 and _jump < 2.0, "%s: she runs over the slipway, not through it: %.2f m, at most %.1f degrees in a frame; %s" % [kind, _dips, _jump, _note + _under])
	var left := 0
	for q in Play.S.slots: if q: left += int(q.n)
	want(left == 0, "paid to the last piece: %s" % bag())
	await secs(3.0)
	var worst := -9.0
	for u: float in [-0.46, -0.42, -0.34, -0.2, 0.0, 0.2, 0.34, 0.42, 0.46]:
		var q := c.beside(0.0, float(c.M.L) * u)
		worst = maxf(worst, Land.height(q.x, q.y) - Keels.side(c.M, float(c.M.L) * u)[4])
	want(worst < 0.05, "there is water under her keel: %.2f, she draws %.2f, coast %.1f, on %.3f" % [-worst, c.M.draft, Land.coast(c.x, c.z), c.on])
	want(Ship.near(h().p) != null or dist(c.x, c.z) < float(c.M.L) + 16.0, "she is by him: %.1f m" % dist(c.x, c.z))
	return true

func _build() -> void:
	for kind: String in kinds():
		for i in 3:
			var y: Variant = beach(0.6 + i * 2.1, kind)
			if not want(y != null, "%s: a beach on side %d" % [kind, i]): continue
			say("%s at %.0f, %.0f" % [kind, y.x, y.z])
			if i == 0 or not main.args.has("quick"): await _built(y, kind, ["none", "raider", "cargo"][i])
			Build.clear()
		Ship.crew([])

func _pier() -> void:
	var Y = load("res://tests/play_yard.gd")
	for kind: String in kinds():
		var y: Variant = Y.place(kind, true)
		if not want(y != null and y.k == "yardP", "%s: a pier with its yard" % kind): continue
		want(Shipyard.no_room(y, kind) == "", "%s has room there: %s" % [kind, Shipyard.no_room(y, kind)])
		await _built(y, kind)
		Build.clear()

## A ship of that kind out where there is room, with him at the helm and so many hands.
func _out(kind: String, hands := 0, at := Vector2(NAN, 0)) -> Ship.Craft:
	for r in Fleet.list().duplicate(): Fleet.forget(r)
	Ship.it._afloat()
	var r := Fleet.add(kind)
	r.laid = Keels.DONE
	var W: Vector2 = Sky3.now.get("blow", Vector2(0.80, 0.35))
	if is_nan(at.x): at = _open(W)
	r.merge({"x": at.x, "z": at.y, "yaw": atan2(W.x, W.y) + 0.7}, true)
	var c := Ship.it._out(r)
	Ship.hand(c)
	if hands: Ship.crew(_men(hands))
	h().p = Vector3(c.x + float(c.M.B) * 0.5 + 0.5, 0.2, c.z)
	h().drawn = 0.0
	Ship.board(c)
	await until(func(): return h().fixed != null and not Hull.leaping() and Play.S.aboard == 3, 8.0)
	return c

func _men(n: int) -> Array:
	var F := Crew.folk(n, main)
	for f: Fig in F: f.visible = false
	return F

func _open(W: Vector2) -> Vector2:
	var best := Vector3(0, 0, -1e9)
	for x in range(-900, 1500, 50):
		for z in range(-900, 1200, 50):
			var o := 1e9
			for d in [0.0, 80.0, 160.0]: o = minf(o, -Land.coast(x + W.normalized().x * d, z + W.normalized().y * d))
			if o < 140.0 and o > best.z: best = Vector3(x, z, o)
	return Vector2(best.x, best.y)

func _sail() -> void:
	var last := 0.0
	for kind: String in kinds():
		for full in [false, true]:
			var c := await _out(kind, Keels.marks(kind).oars.size() if full else 0)
			want(Play.S.aboard == 3, "%s: at the helm, %d hands" % [kind, c.men()])
			var line := "%s, %d of %d hands:" % [kind, c.men(), c.oars()]
			if full:
				tap(KEY_W)
				await secs(12.0)
				line += " oars %.1f," % c.v
				want(c.rows and c.v > 0.8 * Ship.most(c, 0, true), "%s rows at %.1f of %.1f" % [kind, c.v, Ship.most(c, 0, true)])
			for i in 2:
				tap(KEY_W)
				await secs(12.0)
				want(c.sail == i + 1 and c.v > 0.75 * Ship.most(c, i + 1), "%s under %s: %.1f of %.1f" % [kind, ["half her sail", "all of it"][i], c.v, Ship.most(c, i + 1)])
				line += " sail %.1f," % c.v
			var y0 := c.yaw
			key(KEY_A, true)
			await secs(3.0)
			key(KEY_A, false)
			line += " turns %.0f degrees in three seconds," % rad_to_deg(absf(angle_difference(y0, c.yaw)))
			await secs(1.0)
			for i in 3: tap(KEY_S)
			await secs(1.0)
			want(c.sail == 0 and not c.rows, "%s: S takes all in" % kind)
			var from := Vector2(c.x, c.z)
			await until(func(): return absf(c.v) < 0.5, 40.0)
			line += " and glides %.0f m" % from.distance_to(Vector2(c.x, c.z))
			say(line)
			Ship.crew([])
			_down()

## At dusk the wind lies down (Weather.calm): what she makes then, alone at the helm, beside what she makes at noon, with a fair wind and into its eye.
func _dusk() -> void:
	for kind: String in kinds():
		for from: float in [0.7, PI]:
			var v := []
			for t: float in [12.0, 20.4]:
				Play.S.day.n = 1
				Play.S.day.t = t
				var c := await _out(kind)
				await secs(3.0)
				for i in 2: tap(KEY_W)
				await secs(1.0)
				var a: Vector2 = Sky3.now.get("blow", Vector2(0.80, 0.35))
				c.yaw = atan2(a.x, a.y) + from
				for i in 10:
					Play.S.day.t = t
					await secs(2.0)
				v.append(c.v)
				say("   %s at %.1f, %s: wind %.2f, %.2f m a second" % [kind, t, "fair" if from < 1.0 else "into its eye", (Sky3.now.blow as Vector2).length(), c.v])
				_down()
			want(v[1] > 0.85 * v[0], "%s at dusk makes %.0f in a hundred of what she makes at noon" % [kind, 100.0 * v[1] / v[0]])

func _down() -> void:
	h().fixed = null
	Play.S.aboard = 0
	Hull._way = null

func _ground() -> void:
	for kind: String in kinds():
		var stuck := 0
		var n := 0
		for i in 8:
			var a := i * TAU / 8.0 + 0.2
			var at := Vector2.ZERO
			var sea := false
			for r in range(420, 60, -2):
				var q := Vector2(378.0 + sin(a) * r, 107.0 + cos(a) * r)
				if Land.coast(q.x, q.y) < -14.0: sea = true
				elif sea and at == Vector2.ZERO: at = q
			if at == Vector2.ZERO: continue
			var home := Frost.landward(at.x, at.y)
			at -= home * float(Keels.marks(kind).L)
			var c := await _out(kind, 0, at)
			c.yaw = atan2(home.x, home.y) + [0.0, 0.5, -0.5][i % 3]
			c.sail = 2
			c.v = 6.0
			await until(func(): return absf(c.v) < 0.2 and c.on > 0.0, 14.0)
			await secs(1.5)
			var p := Vector2(c.x, c.z)
			var on := c.on
			var to: Variant = Ship.ashore()
			n += 1
			key(KEY_S, true)
			var off := func() -> bool: return c.on <= 0.004 and p.distance_to(Vector2(c.x, c.z)) > 5.0
			await until(off, 16.0)
			for k in [KEY_A, KEY_D]:
				if off.call(): break
				key(k, true)
				await until(off, 13.0)
				key(k, false)
			key(KEY_S, false)
			if not off.call():
				stuck += 1
				say("   %s does not come off at %.0f, %.0f: on %.3f, yaw %.2f" % [kind, c.x, c.z, c.on, c.yaw])
			want(to != null or on <= 0.004, "%s on the sand at %.0f, %.0f: he can step ashore" % [kind, p.x, p.y])
			_down()
		want(stuck == 0, "%s: %d times on the sand, stuck %d" % [kind, n, stuck])

func _deck() -> void:
	for kind: String in kinds():
		var c := await _out(kind)
		tap(KEY_SPACE)
		await secs(0.7)
		if kind == "faering":
			say("   faering: after Space he is %s, on deck %s" % [Play.S.aboard, Ship.on_deck()])
		if not want(Ship.on_deck() and not Play.S.aboard, "%s: he lets go the helm and stands on her deck" % kind): continue
		var bad := 0
		var low := 9.0
		var high := -9.0
		var far := [0.0, 0.0]
		for leg: float in [1.0, -1.0, 1.0]:
			for i in 90:
				var mid := c.inv() * (h().p as Vector3)
				main.view.yaw = c.yaw + (0.0 if leg > 0.0 else PI) + 0.35 * sin(i * 0.21)
				if kind == "knarr" and absf(mid.z) < 3.0: main.view.yaw = c.yaw + (0.0 if leg > 0.0 else PI) - 0.9 * mid.x * leg      # by the steps out of her hold
				key(KEY_W, true)
				await secs(float(c.M.L) / 4.4 / 78.0)
				var q := c.inv() * (h().p as Vector3)
				far = [minf(far[0], q.z), maxf(far[1], q.z)]
				var up := q.y - Ship.boards(c, q.x, q.z)
				low = minf(low, up)
				high = maxf(high, up)
				if not Ship.on_deck() or h().swim: bad += 1
			key(KEY_W, false)
			await secs(0.3)
		want(bad == 0, "%s: he walks her from %.1f to %.1f (she is %.1f long) and never leaves her: %d" % [kind, far[0], far[1], c.M.L, bad])
		want(low > -0.45 and high < (1.1 if kind == "knarr" else 0.8), "%s: his feet are on her boards, %.2f under to %.2f over" % [kind, low, high])
		want(far[1] - far[0] > float(c.M.L) * 0.55, "%s: he comes from end to end" % kind)
		# and over her side, amidships
		var at := -3.2 if kind == "knarr" else -1.4
		h().p = c.at() * Vector3(0.6, Ship.boards(c, 0.6, at) + 0.05, at)
		h().v = Vector3.ZERO
		await secs(0.2)
		main.view.yaw = c.yaw + PI / 2.0
		key(KEY_W, true)
		await secs(0.3)
		tap(KEY_SPACE)
		await until(func(): return h().swim, 5.0)
		key(KEY_W, false)
		want(h().swim, "%s: a leap over her side, and he swims" % kind)
		look(c.x, c.z)
		key(KEY_W, true)
		await until(func(): return Ship.near(h().p) != null, 4.0)
		key(KEY_W, false)
		await secs(0.3)
		want(Ship.near(h().p) != null, "%s: from the water he can climb aboard: %s" % [kind, label()])
		if label() == "Go aboard":
			await use("Go aboard")
			await until(func(): return Play.S.aboard == 3 and not Hull.leaping(), 6.0)
			want(Play.S.aboard == 3, "%s: and he does" % kind)
		_down()

func _crew() -> void:
	for kind: String in kinds():
		var y: Variant = beach(1.6, kind)
		if y == null: continue
		var r := Fleet.add(kind)
		r.laid = Keels.DONE
		r.merge(Shipyard.berth(y, kind), true)
		var c := Ship.it._out(r)
		Ship.hand(c)
		var n := Ship.seats().size()
		var F := Crew.folk(n + 2, main)
		for i in F.size():
			var a := i * 2.4
			var p := Vector2(y.x - sin(y.a) * 3.0, y.z - cos(y.a) * 3.0) + Vector2(sin(a), cos(a)) * (0.8 + 0.25 * i)
			F[i].position = Vector3(p.x, Land.height(p.x, p.y), p.y)
		await tp(y.x, y.z)
		Ship.crew(F)
		await until(func(): return c.hands.men.all(func(q): return q.part == 4), 45.0)
		want(c.hands.men.size() == n and c.hands.men.all(func(q): return q.part == 4), "%s: %d of %d are in their places (%s)" % [kind, c.hands.men.filter(func(q): return q.part == 4).size(), n, c.hands.men.map(func(q): return q.part)])
		var off := 0.0
		for q in c.hands.men: off = maxf(off, (Vector2(q.f.global_position.x, q.f.global_position.z)).distance_to(Vector2((c.at() * q.place.p).x, (c.at() * q.place.p).z)))
		want(off < 0.6, "%s: they are where they sit, %.2f m off at most" % [kind, off])
		want(c.men() == c.oars(), "%s: every oar has its man" % kind)
		var told := [0]
		c.hands.ashore(Vector2(y.x, y.z), func(_l): told[0] += 1)
		await until(func(): return told[0] == 1, 60.0)
		want(told[0] == 1 and c.hands.men.is_empty(), "%s: they have stepped ashore, and whoever asked is told once" % kind)
		var wet := F.slice(0, n).filter(func(f): return Land.height(f.global_position.x, f.global_position.z) < -0.4)
		want(wet.is_empty(), "%s: on dry land, all but %d" % [kind, wet.size()])
		Ship.crew(F)
		Fleet.forget(r)
		Ship.it._afloat()
		want(F.slice(0, n).all(func(f): return not f.visible), "%s: when she is no more nobody sits on where she lay" % kind)
		for f in F: f.queue_free()
		Ship.it._afloat()
		Build.clear()

func _fleet() -> void:
	var y: Variant = beach(1.6, "snekke")
	_kept = {"y": [y.x, y.z], "ships": []}
	var spots := [Vector2(0, 0), Vector2(60, 20), Vector2(-50, 40)]
	var L := ["karve", "faering", "snekke"]
	for i in 3:
		var r := Fleet.add(L[i])
		r.laid = Keels.DONE
		r.look = {"sail_a": ["red", "bone", "red"][i], "rail": "bare", "tar": ["pine", "dark", "black"][i]}
		r.merge(Shipyard.berth(null if i else y, L[i]), true)
		var c := Ship.it._out(r)
		if i: Ship.set_at(c, c.x + spots[i].x * 0.2, c.z + spots[i].y * 0.2, c.yaw)
		await secs(0.2)
	want(Ship.all.size() == 3, "three ships lie in the water")
	for i in 3: for j in i: want(Vector2(Ship.all[i].x - Ship.all[j].x, Ship.all[i].z - Ship.all[j].z).length() > 3.0, "%s and %s do not lie in each other" % [L[i], L[j]])
	Fleet.call_her(Fleet.list()[1], "  Little   Tern ")
	want(Fleet.list()[1].name == "Little Tern", "her name is what he calls her: '%s'" % Fleet.list()[1].name)
	want(UiChart.living().filter(func(m): return m.get("pic", "") == "ship").size() == 3, "all three are on the map")
	var names := {}
	for i in 60: names[Fleet.roll("snekke")] = 1
	want(names.size() >= 6, "%d names to roll" % names.size())
	await secs(1.0)
	for c in Ship.all: _kept.ships.append([int(c.rec.id), c.rec.name, c.x, c.z, c.yaw, c.rec.look.duplicate()])
	Play.trial = true
	Play.slot = 74
	Play.save()
	_leg = "fleet"
	Main.pending = {"slot": 74}
	get_tree().reload_current_scene()

func _fleet_after() -> void:
	await secs(1.0)
	want(Ship.all.size() == 3, "three ships after the load: %d" % Ship.all.size())
	for q: Array in _kept.ships:
		var c := Ship.craft(q[0])
		if not want(c != null, "%s is there" % q[1]): continue
		want(c.rec.name == q[1] and Vector2(c.x - q[2], c.z - q[3]).length() < 2.5 and absf(angle_difference(c.yaw, q[4])) < 0.2, "%s lies where he left her: %.1f m off" % [q[1], Vector2(c.x - q[2], c.z - q[3]).length()])
		want(Ship.look(c.rec).tar == q[5].tar, "%s wears what she wore" % q[1])
	var ys := Shipyard.yards()
	if not want(ys.size() == 1, "the slip stands"): return
	var y: Build.Piece = ys[0]
	var far: Ship.Craft = Ship.craft(_kept.ships[1][0])
	Ship.set_at(far, far.x + 300.0, far.z - 200.0, 0.0)
	want(Shipyard.call_ship(far.rec, y), "called to the yard")
	await secs(1.0)
	want(Vector2(far.x - y.x, far.z - y.z).length() < 45.0, "she has come: %.0f m from the slip" % Vector2(far.x - y.x, far.z - y.z).length())
	for c in Ship.all: if c != far: want(Vector2(c.x - far.x, c.z - far.z).length() > 3.0, "and lies clear of %s: %.1f m" % [c.rec.name, Vector2(c.x - far.x, c.z - far.z).length()])
	# broken: she stands at the yard again with her sides whole
	var id := int(far.rec.id)
	Shipyard.wrecked(far.rec)
	await secs(0.5)
	want(Fleet.of(id) != null and int(Fleet.of(id).laid) == (4 if far.rec.kind == "faering" else 3) and Fleet.at_yard(y) == Fleet.of(id), "wrecked, she is at his yard with her ribs whole")
	want(Ship.all.size() == 2 and Shipyard.it.stands.size() == 1, "and floats no longer: %d, %d" % [Ship.all.size(), Shipyard.it.stands.size()])
	Shipyard.wrecked(Ship.all[0].rec)
	await secs(0.5)
	want(Fleet.list().size() == 3 and Ship.all.size() == 2, "no yard free, she drifts home by herself: %d ships, %d afloat" % [Fleet.list().size(), Ship.all.size()])

func _old() -> void:
	var at: Dictionary = Boat.b.rec if Boat.b.get("rec") else {}
	var b := Boat.b
	Play.S.erase("fleet")
	Play.S.c1.ship = {"n": 3, "x": b.x + 9.0 * sin(b.yaw), "z": b.z + 9.0 * cos(b.yaw), "yaw": b.yaw, "look": {"sail_a": "bone", "pattern": "plain", "rail": "bare", "head": "curl"}}
	Play.trial = true
	Play.slot = 75
	Play.save()
	_kept = Play.S.c1.ship.duplicate(true)
	_leg = "old"
	Main.pending = {"slot": 75}
	get_tree().reload_current_scene()

func _old_after() -> void:
	await secs(1.0)
	var c := Ship.at()
	if not want(c != null and c.rec.kind == "karve", "the karve of an old save floats"): return
	want(Vector2(c.x - _kept.x, c.z - _kept.z).length() < 3.0, "where she lay: %.1f m off" % Vector2(c.x - _kept.x, c.z - _kept.z).length())
	want(Ship.look().sail_a == "bone" and Ship.look().rail == "bare", "in her old looks")
	want(Ship.stage() == 3 and str(c.rec.name) != "", "and she has a name: %s" % c.rec.name)
	# one half built in the old way
	await _afresh()
	var y: Variant = beach(1.6, "karve")
	Play.S.fleet = {"list": [], "at": 0, "n": 0}
	Play.S.c1.ship = {"n": 2}
	Ship.it._afloat()
	Shipyard.it.show_all()
	await secs(0.5)
	want(Fleet.at_yard(y) != null and Ship.stage() == 2, "one half built stands on his slip: stage %d, %s" % [Ship.stage(), Fleet.at_yard(y)])

func _ice() -> void:
	var c := await _out("karve2", 4)
	Ship.crew([])
	_down()
	Play.S.season = "winter"
	Play.S.turned = 3
	Ice.settle()
	var home := Vector2.ZERO
	for i in 40: for r in range(90, 420, 6):
		var q := Vector2(378.0 + sin(i * 0.157) * r, 107.0 + cos(i * 0.157) * r)
		if home == Vector2.ZERO and Land.coast(q.x, q.y) < -12.0 and Land.height(q.x, q.y) < -2.0 and Frost.holds(q.x, q.y): home = q
	Ship.set_at(c, home.x, home.y, 0.4)
	await secs(3.0)
	var p := Vector2(c.x, c.z)
	say("   ice where she lies: %s, iced %s" % [Frost.holds(c.x, c.z), c.iced()])
	if not want(c.iced(), "she is frozen in"): return
	await tp(c.x + 4.0, c.z)
	await secs(5.0)
	want(p.distance_to(Vector2(c.x, c.z)) < 0.3 and absf(c.r) < 0.03, "she lies still in the ice: %.2f m, roll %.3f" % [p.distance_to(Vector2(c.x, c.z)), c.r])
	want(Ship.near(h().p) == null, "and is not boarded")

## On the building ground:   ground=build only=free
func _free() -> void:
	want(Grounds.gratis(), "everything is free here")
	var g := {}
	for i in 200:
		for r in range(4, 260, 4):
			var p := Vector2(h().p.x, h().p.z) + Vector2(sin(i * 0.0314), cos(i * 0.0314)) * r
			if g or absf(Land.coast(p.x, p.y) - 5.0) > 2.0: continue
			var n := {"k": "slip", "x": p.x, "z": p.y, "y": 0.0, "a": 0.0}
			Ship.settle(n)
			if Ship.refuse(n) == "": g = n
	if not want(not g.is_empty(), "a shore for the yard"): return
	for kind: String in kinds():
		var y := Build.place("slip", g.x, g.y, g.z, g.a)
		want(Shipyard.no_room(y, kind) == "", "%s has room: %s" % [kind, Shipyard.no_room(y, kind)])
		Shipyard.choose(y, kind)
		want(await shipwright(), "%s is built of nothing" % kind)
		await secs(1.0)
		want(Ship.at() != null and Ship.at().rec.kind == kind, "and floats")
		Build.clear()
