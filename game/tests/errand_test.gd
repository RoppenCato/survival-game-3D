extends SceneTree
## The runner of the errands on a bare ground, without a scene: some hundred days of a village of nine and a town of thirty made of nothing but places.   sh tools/test.sh errand_test [days=60]
## No two at one place, never two alike within sight unless it is done together, nobody idle for more than eight seconds, every errand to its end, everybody's clock his own, the washing out by noon and in by night.

const DT := 0.5
var days := 40
var bad := {}

func _init() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("days="): days = int(a.substr(5))
	var t := Time.get_ticks_msec()
	_run("a village", 9, 60.0, 1)
	_run("a hamlet", 3, 40.0, 1)
	_run("a town", 30, 150.0, 4)
	_run("a market", 10, 60.0, 1)
	print("%d s" % ((Time.get_ticks_msec() - t) / 1000))
	for k: String in bad: print("!! %s: %d" % [k, bad[k]])
	print("ERRANDS: ", "right" if bad.is_empty() else "%d faults" % bad.size())
	quit(0 if bad.is_empty() else 1)

func _fault(s: String) -> void: bad[s] = bad.get(s, 0) + 1

const CALL := ["godi", "elder", "farmer", "weaver", "farmer", "smith", "weaver", "fisher", "weaver", "merchant"]

func _ground(n: int, wide: float, times: int) -> Errand.Ground:
	var g := Errand.Ground.new()
	var r := RandomNumberGenerator.new()
	r.seed = n
	var homes := []
	for i in ceili(n / 2.0): homes.append({"x": r.randf_range(-wide, wide) / 2.0, "z": r.randf_range(-wide, wide) / 2.0})
	var put := func(kind: String, many: int, most := 1, home: Variant = null, o := {}) -> void:
		for i in many:
			var T := Errand.Thing.new()
			T.most = most
			T.n = kind
			T.full = o.get("full", false)
			var at := Vector2(r.randf_range(-wide, wide), r.randf_range(-wide, wide)) / 2.0
			if home: at = Vector2(home.x, home.z) + Vector2(r.randf_range(-3, 3), r.randf_range(-3, 3))
			T.at = at      # as Offers does: nobody is set down for a talk where goods are sold
			for j in o.get("at", 2):
				var p := Errand.Place.new()
				p.x = at.x + j * 0.9
				p.z = at.y
				p.home = home
				p.work = o.get("do", "")
				p.sit = o.get("sit", false)
				p.open = o.get("open", home == null)
				p.thing = T
				T.kin.append(p)
				Offers.add(g, kind, p)
	for h: Dictionary in homes:
		put.call("door", 2, 1, h, {"at": 1, "open": true})
		put.call("sill", 1, 1, h, {"at": 1, "open": true, "do": "sweep"})
		put.call("nail", 1, 1, h, {"at": 1, "open": true, "do": "hang_lantern"})
		if r.randf() < 0.6: put.call("dough", 1, 1, h, {"do": "knead"})
		put.call("hearth", 4, 1, h, {"at": 1, "sit": true})
		put.call("pot", 1, 1, h, {"do": "stir"})
		put.call("fire", 1, 1, h, {"do": "feed_fire"})
		if r.randf() < 0.6: put.call("quern", 1, 1, h, {"do": "grind"})
		if r.randf() < 0.6: put.call("loom", 1, 1, h, {"do": "weave", "at": 1})
	for q: Array in [["water", 1, 2, {"do": "haul", "at": 3}], ["pour", 2, 1, {"do": "pour"}], ["block", 2, 1, {"do": "split"}], ["pile", 2, 1, {"do": "stack"}], ["rack", 2, 2, {"do": "hang_fish", "at": 3}], ["net", 1, 2, {"do": "mend"}],
		["line", 1, 1, {"do": "hang", "full": true}], ["bellows", 1, 1, {"do": "bellows", "at": 1}], ["bench", 1, 1, {"do": "knock"}], ["hay", 2, 2, {"do": "fork"}], ["bed", 3, 1, {"do": "weed"}], ["seat", 5, 2, {"sit": true}],
		["wares", 2, 2, {"do": "look_wares"}], ["ship", 1, 1, {"at": 1}], ["store", 1, 1, {"at": 1}], ["meadow", 9, 1, {"at": 1}], ["stroll", 16, 1, {"at": 1}], ["eaves", 4, 2, {"open": false}], ["view", 3, 1, {"at": 1}], ["shore", 4, 1, {"at": 1, "do": "wash"}],
		["well", 1, 1, {"do": "draw"}], ["fire", 1, 1, {"do": "feed_fire"}], ["hens", 1, 1, {"at": 1, "do": "scatter"}], ["eggs", 1, 1, {"at": 1, "do": "pick_bend"}], ["flowers", 2, 1, {"do": "pick"}], ["hull", 1, 2, {"do": "tar"}],
		["vat", 1, 1, {"at": 1, "do": "vat"}], ["jetty", 1, 1, {"at": 1, "sit": true, "full": true}], ["cones", 1, 3, {"at": 3, "do": "play_ground"}],
		["dice", 1, 2, {}], ["tafl", 1, 2, {"sit": true, "full": true}], ["glima", 1, 2, {}], ["ringside", 1, 3, {"at": 3, "do": "clap"}], ["ball", 1, 2, {}],
		["altar", 1, 1, {"at": 1, "do": "bless"}], ["logs", 4, 2, {"sit": true}], ["eve", 3, 2, {}]]: put.call(q[0], q[1] * times, q[2], null, q[3])
	for i in 2 * times:      # a cart's stands, and the cart at the first
		var T := Errand.Thing.new()
		T.n = "cartStand"
		T.full = i == 0
		var at := Vector2((i * 2 - 1) * wide * 0.3, (i % 2) * wide * 0.2)
		for q: Array in [["shafts", 0.0, 0.0], ["stand", 0.0, 0.0], ["cartside", 1.3, 1.45]]:
			var p := Errand.Place.new()
			p.x = at.x + q[1]
			p.z = at.y + q[2]
			p.thing = T
			p.work = "take_up" if q[0] == "cartside" else ""
			T.kin.append(p)
			Offers.add(g, q[0], p)
	for i in g.has.wares.size() / 2:      # one who sells behind the first of them, and the end of the stall where the hands are shaken
		var p: Errand.Place = g.has.wares[i * 2]
		p.thing.most = 5
		for k: Array in [["behind", 0.45, -1.9, "show_wares"], ["stool", -0.45, -1.9, ""], ["deal", 2.4, -0.4, "bargain"], ["deal", 2.4, -1.45, "bargain"]]:
			var o := Errand.Place.new()
			o.x = p.x + k[1]
			o.z = p.z + k[2]
			o.work = k[3]
			o.thing = p.thing
			p.thing.kin.append(o)
			Offers.add(g, k[0], o)
	for p: Errand.Place in g.has.bellows:
		for k: Array in [["anvil", 1.2], ["quench", 2.0]]:
			var o := Errand.Place.new()
			o.x = p.x + k[1]
			o.z = p.z
			o.work = {"anvil": "forge_iron", "quench": "quench"}[k[0]]
			o.thing = p.thing
			p.thing.kin.append(o)
			Offers.add(g, k[0], o)
	Errand.neighbours(g)
	for i in n:
		var q := Errand.One.new()
		q.n = "nr %d" % i
		q.tags = PackedStringArray([CALL[i % CALL.size()], "woman" if i % 2 else "man"])
		if i % 7 == 1: q.tags.append("old")
		if n == 10 and i in [2, 4, 5]: q.tags.append("counter")      # three for its two stalls: each is relieved in his turn
		if n >= 4 and i >= n - maxi(2, n / 12):      # the last are children, the first ones'
			q.tags = PackedStringArray(["child", "small" if i % 2 else "big"])
			q.kin = [g.who[i % 3]] as Array[Errand.One]
			g.who[i % 3].young.append(q)
			q.up_at = 6.2
			q.bed_at = 20.2
		q.seed_ = i * 7 + n
		q.home = homes[i % homes.size()]
		Errand.plan(q)
		g.who.append(q)
	return g

func _run(what: String, n: int, wide: float, times: int) -> void:
	var g := _ground(n, wide, times)
	Errand.rnd.seed = 5
	var began := {}
	var alone := {}            # how long each has stood with nothing
	var to := {}               # [seconds left, walking]
	var hung := 0
	var left := [0]
	var shook := [0]
	g.leaves = func(_w: String, _p: Errand.Place, _q: Errand.One) -> void: left[0] += 1
	var two := {}              # each thing for two: how often somebody came to it, and how often they were two
	var rises := {}
	for day in days:
		g.day = day
		g.season = ["summer", "autumn", "winter", "spring"][day / 5 % 4]
		var rain_from := 9.0 + day % 7 if day % 4 == 3 else 99.0
		g.hour = 4.6
		for q in g.who: to[q] = [0.0, false]
		var noon := false
		while g.hour < 23.6:
			g.hour += DT / 95.0
			var wet: bool = g.hour > rain_from and g.hour < rain_from + 3.0
			if wet != g.wet:
				g.wet = wet
				for q in g.who: if not Errand.turns(g, q) and to[q][0] > 4.0 and not to[q][1]: to[q][0] = randf() * 4.0
			for q in g.who:
				to[q][0] -= DT
				if q.now >= 0.0:
					if not to[q][1]: to[q][0] = q.now
					q.now = -1.0
				if q.mate and q.does == "bargain" and q.mate.does == "bargain" and q.here and q.mate.here: shook[0] += 1
				if to[q][1]:      # on his way
					if to[q][0] > 0.0: continue
					to[q][1] = false
					q.x = q.place.x
					q.z = q.place.z
					q.yaw = q.place.yaw
					Errand.arrives(g, q)
					to[q][0] = q.stay
					if Errand._by_two(q):
						two.get_or_add(q.act, [0, 0])[0] += 1
						if q.mate: two[q.act][1] += 1
						if q.mate and q.stay < 25.0: _fault("%s: two at %s for no more than %d s" % [what, q.act, q.stay])
					if q.does == "" and not q.sits and q.mate == null and q.place.one == null and q.stay > 8.0 and not Errand._by_two(q) and not q.act in ["chase", "follow", "look_on"]: _fault("%s stands %d s with empty hands in %s" % [what, q.stay, q.act])
					continue
				if to[q][0] > 0.0: continue
				if Errand.waits(q):
					to[q][0] = 1.0
					alone[q] = alone.get(q, 0.0) + 1.0 if q.called else 0.0
					if alone[q] > 40.0: _fault("somebody is waited for more than forty seconds")
					continue
				alone[q] = 0.0
				var was: String = q.act
				var p := Errand.next(g, q)
				if q.act and q.act != was: began["%s" % q.act] = began.get(q.act, 0) + 1
				if q.act == "supper" and was != "supper": rises.get_or_add(day, []).append(g.hour)
				if p == null:
					if Errand.asleep(g, q): to[q][0] = 60.0
					else:
						to[q][0] = 4.0
						_fault("%s finds nothing to do at %d" % [what, int(g.hour)])
					continue
				to[q] = [Vector2(q.x, q.z).distance_to(Vector2(p.x, p.z)) / (3.1 if q.runs else 1.3), true]
				if p.by != q: _fault("goes to a place that is not his: " + q.act)
			if int(g.hour * 40.0) != int((g.hour - DT / 95.0) * 40.0): _look(g, what)
			if g.hour > 13.0 and not noon and g.has.line.any(func(p: Errand.Place) -> bool: return p.thing.full):
				noon = true
				hung += 1
		for q in g.who: if q.act and not q.act in ["home", "indoors"]: Errand.drop(g, q)
	for q in g.who: if q.called or q.fellow or q.mate and q.mate.mate != q: _fault("somebody is still bound to another in the night")
	for q in g.who:      # or they would hold on to each other for good
		q.kin = []
		q.young = []
	var all := 0
	for k: String in began: all += began[k]
	var L := began.keys()
	L.sort_custom(func(a: String, b: String) -> bool: return began[a] > began[b])
	print("%s: %d of them, %d days, %d errands (%.1f each a day), %d left out for want of room, washing out at noon on %d days, %d traces" % [what, n, days, all, float(all) / n / days, g.lost, hung, left[0]])
	print("    %.1f bargains struck a day" % (shook[0] * DT / 2.0 / Errand.BARGAIN / days))
	print("    two over one thing, came and were two: ", two)
	print("   ", ", ".join(L.map(func(k: String) -> String: return "%s %.1f" % [k, float(began[k]) / days])))
	var never: Array = Acts.ALL.keys().filter(func(k: String) -> bool: return not began.has(k))
	print("    never: ", never)
	var spread := 0.0
	for d: int in rises: spread += (rises[d].max() - rises[d].min()) / rises.size()
	print("    supper begins over %.1f hours" % spread)

## A look at them all: who shares a place, who does the same within sight.
func _look(g: Errand.Ground, what: String) -> void:
	for i in g.who.size():
		var a: Errand.One = g.who[i]
		if a.act == "" or a.place == null: continue
		for j in i:
			var b: Errand.One = g.who[j]
			if b.act == "" or b.place == null: continue
			if a.place == b.place: _fault("%s: two at one place, %s and %s" % [what, a.act, b.act])
			var d := Vector2(a.place.x, a.place.z).distance_to(Vector2(b.place.x, b.place.z))
			if a.here and b.here and d < 0.6 and a.mate != b: _fault("%s: two in one another, %s and %s" % [what, a.act, b.act])
			if a.act == b.act and a.act != "stroll" and a.fellow != b and int(Acts.ALL[a.act].get("with", 1)) < 2 and not (a.act in ["wares", "market"] and g.stalls.size() > 2) and a.here and b.here and d < Acts.ALIKE and a.place == Errand._main(a.steps, a.at) and b.place == Errand._main(b.steps, b.at): _fault("%s: two alike within sight, %s" % [what, a.act])
