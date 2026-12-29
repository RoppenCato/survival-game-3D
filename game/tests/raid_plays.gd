extends RaidBot
## Raids by itself, over and over, each time another way, and says how each went: the balance is read from that (tools/raids.py counts it up).
##   GODOT="--fixed-fps 60 --headless" T=900 sh tools/run.sh ground=raid bot=raid_plays most=880 n=40 [place=skarvik] [manner=careful] [crew=3] [seed=5]
## careful: by night, bent, one post at a time; half of it is enough, and he runs when it gets hot. bold: at noon, straight in. greedy: as careful, but he does not go before everything is aboard.
static var run := 0
static var rnd := RandomNumberGenerator.new()
const MANNERS := ["careful", "bold", "greedy"]
const LONGEST := 1500.0           ## seconds of a raid, and he has had enough

static var manner := "careful"
var got_stuck := 0
var fights := 0.0
var _left := false
var _tried := {}
var _rests := 0
var _again := 0
var _what := ""

func play() -> void:
	if main.args.has("whole"): lean = false      # the whole game stepped, not only what a raid is made of
	if run == 0: rnd.seed = int(main.args.get("seed", "7"))
	else: await _one()
	if run >= int(main.args.get("n", "10")): return
	run += 1
	var O := RaidGround.O
	O.place = main.args.place if main.args.has("place") else RaidPlaces.ids()[(run - 1) % RaidPlaces.ids().size()]
	manner = main.args.manner if main.args.has("manner") else MANNERS[((run - 1) / (1 if main.args.has("place") else RaidPlaces.ids().size())) % MANNERS.size()]
	var fits := int(RaidPlaces.rows()[O.place].fits)
	var n: int = int(main.args.crew) if main.args.has("crew") else maxi(0, fits + [0, 0, -2, 1][rnd.randi() % 4])
	var all := RaidGround.everybody()
	O.crew = all.slice(0, n)
	O.hour = float(main.args.hour) if main.args.has("hour") else 13.0 if manner == "bold" else 0.5
	O.arms = ["ironSword", "raidAxe", "elmBow", "torch", Hook.THING]
	O.shield = true
	O.wear = main.args.get("wear", "wolf")
	O.by = "sea"
	seed(int(main.args.get("seed", "7")) * 1000 + run)
	Main.it.ground("raid")
	await secs(60.0)

func _one() -> void:
	UI.shut(true)
	seed(int(main.args.get("seed", "7")) * 1000 + run)
	var worth := RaidLoot.wealth()
	via = ""
	hurt_ = 0.0
	meter = RaidMeter.new()
	main.hands.sneak_on = manner != "bold"
	Play.S.hand = 0
	Play.wear()
	await secs(0.3)
	var t0 := secs_played
	var waited := 0.0
	while Raid.here != "" and secs_played - t0 < LONGEST:
		if h().down:
			await secs(1.0)
			continue
		if await _danger(): continue
		if Play.S.hp < Play.max_hp() * 0.55 and _rests < 5 and Raid.roused >= 0.0 and not _hot(24.0):      # it is quiet round him: a bite, and he gets his breath back before he goes on
			_rests += 1
			key(KEY_6, true)
			await step(2)
			key(KEY_6, false)
			await until(func() -> bool: return _hot(16.0) or Play.S.hp > Play.max_hp() * 0.8, 25.0)
			continue
		if _enough(): break
		var q: Variant = _next()
		if q == null:
			# what is left is too much for him: his fellows carry it, and he stays until they have
			if Fellow.standing().size() < 2 or waited > 150.0 or RaidLoot.great.all(func(e: Dictionary) -> bool: return e.stowed or e.get("ash", false)): break
			if Fellow.order.k != "carry": Fellow.tell("carry")
			waited += 1.0
			await secs(1.0)
			continue
		await _fetch(q)
	for i in 4:      # who falls on his way down wakes by the ship, and the raid goes on as long as his men stand: then he goes aboard from there
		if Raid.here == "": break
		await until(func() -> bool: return not h().down, 30.0)
		await _off()
	for i in 20:
		if Raid.here == "": break
		await secs(1.0)
	var L := Raid.last
	var o := {"via": via, "place": RaidGround.O.place, "manner": manner, "crew": RaidGround.O.crew.size(), "secs": roundi(secs_played - t0), "home": L.get("home", 0), "of": worth, "how": L.get("how", "?") if Raid.here == "" else "stuck",
		"dead": L.get("dead", 0), "men": L.get("men", 0), "lost": L.get("lost", []).size(), "roused": L.get("roused", false), "stuck": got_stuck, "fight": roundi(fights), "fell": _fell, "hurt": roundi(hurt_), "hp": roundi(Play.S.hp)}
	print("RAID " + JSON.stringify(o))
	print("METER " + JSON.stringify(meter.sums().merged({"p": o.place, "m": manner, "c": o.crew, "run": run})))
	var k := took.keys()
	k.sort_custom(func(a: String, b: String) -> bool: return took[a] > took[b])
	say("microseconds a step: " + ", ".join(k.map(func(q: String) -> String: return "%s %.0f" % [q, took[q] / (secs_played / F)])))

var _fell := 0
var _since := 0.0
var _shots := 0
var _shooting := false
var _still := false
var _was_down := false

var _high := 0.0
func step(n := 1) -> void:
	var y: float = h().p.y
	await super(n)
	if h().p.y - y > 1.2 or h().p.y - Land.height(h().p.x, h().p.z) > 2.5 and _high <= 2.5: say("UP: from %.1f to %.1f at %.1f, %.1f in %d steps, %s" % [y, h().p.y, h().p.x - g.x, h().p.z - g.y, n, str(h().one.get("n", ""))])
	_high = h().p.y - Land.height(h().p.x, h().p.z)
	_since += n * F
	if out != "" and _since > float(main.args.get("every", "12")) and not _shooting:      # out=C:/folder every=12: a picture from his eye so often
		_since = 0.0
		_shooting = true
		_shots += 1
		await pic("%s_%03d" % [RaidGround.O.place, _shots])
		_shooting = false
	if main.args.has("tell") and int(secs_played) % 2 == 0 and int(secs_played - n * F) != int(secs_played):      # tell=1: where he is and what he is about, every other second
		say("battle: %d hold him, %d round them, %d behind; parts out %s; %d of %d of theirs have a fellow; fellows with a man: %d; line %s" % [Melee.holds.size(), Melee.ring.size(), Melee.rear.size(), ", ".join(Melee.parts.map(func(q: Dictionary) -> String: return "%s%d" % ["" if q.out else "-", q.men.filter(func(m: RaidMen) -> bool: return Raid.men.has(m)).size()])),
			Raid.fighters().filter(func(m: RaidMen) -> bool: return m.foe is Foe).size(), Raid.fighters().filter(func(m: RaidMen) -> bool: return m.mood == "roused").size(), Fellow.standing().filter(func(f: Fellow) -> bool: return f.foe != null).size(), Raid.line_state])
		say("%s %.1f, %.1f hp %.0f%s, %d stand (%s), %d of theirs, near: %s; %s" % [_what, h().p.x - g.x, h().p.z - g.y, Play.S.hp, " bent" if main.hands.sneak_on else "", Fellow.standing().size(), Fellow.order.k, Raid.fighters().size(),
			", ".join(_foes(12.0).slice(0, 3).map(func(m: RaidMen) -> String: return "%s %s %.1f" % [m.b.K.n, m.mood, m.b.d])), label()])
	if Raid.roused >= 0.0 and _still:
		var L := Raid.men.filter(func(m: RaidMen) -> bool: return m.mood == "roused")
		say("heard at %.1f, %.1f, on his feet %s; %s" % [h().p.x - g.x, h().p.z - g.y, "bent" if main.hands.sneak_on else "upright", ", ".join(L.map(func(m: RaidMen) -> String: return "%s %.1f, %.1f, %.0f m off" % [m.b.K.get("n", "a man"), m.b.p.x - g.x, m.b.p.z - g.y, m.b.p.distance_to(h().p)]))])
	_still = Raid.roused < 0.0 and Raid.here != ""
	if h().down and not _was_down: _fell += 1
	if Play.S.hp < _hp_: hurt_ += _hp_ - Play.S.hp
	_hp_ = Play.S.hp
	_was_down = h().down

# ---------------------------------------------------------------- what he wants

func _enough() -> bool:
	if manner == "greedy": return false
	var part := float(RaidLoot.home()) / maxf(1.0, RaidLoot.wealth())
	if part >= (0.6 if manner == "careful" else 0.8): return true
	return Play.S.hp < Play.max_hp() * 0.35 and RaidLoot.taken() and Fellow.standing().size() < 3

## The nearest thing worth having that he has not tried in vain twice.
func _next() -> Variant:
	var best: Variant = null
	var m := 1e9
	var at := Vector2(h().p.x, h().p.z)
	for c: Dictionary in RaidLoot.chests:
		if c.open or c.has("hidden") and manner == "bold" or int(_tried.get(str(c.at), 0)) > 1: continue
		var d := at.distance_to(Vector2(c.at.x, c.at.z)) - RaidLoot.value(c.in) * 2.0
		if d < m:
			m = d
			best = {"c": c, "at": Vector2(c.at.x, c.at.z), "k": str(c.at)}
	if Fellow.standing().size() < 2 or Raid.roused < 0.0:
		for q: Dictionary in RaidLoot.great:
			if q.stowed or q.by != null or q.get("ash", false) or int(_tried.get(str(q.at), 0)) > 1: continue
			var d := at.distance_to(Vector2(q.at.x, q.at.z)) + 14.0
			if d < m:
				m = d
				best = {"g": q, "at": Vector2(q.at.x, q.at.z), "k": str(q.at)}
	return best

func _fetch(q: Dictionary) -> void:
	_what = "for %s" % (q.c.label if q.has("c") else RaidLoot.GREAT[q.g.k].n)
	_tried[q.k] = int(_tried.get(q.k, 0)) + 1
	if Fellow.standing().size() >= 2 and Raid.roused >= 0.0 and not _hot(26.0) and Fellow.order.k != "carry": Fellow.tell("carry")
	elif Fellow.crew.size() and Raid.roused < 0.0 and Fellow.order.k != "with": Fellow.tell("with")
	if not await _inside(q.at): return
	var bar: Variant = null
	for b: Dictionary in WaysIn.bars: if b.kind != "gate" and b.room != null and is_same(b.room, Houses.room_at(q.at.x, q.at.y)): bar = b
	if bar == null: bar = WaysIn.way_out(q.at, Vector2(h().p.x, h().p.z))      # it lies in a back room, and the bar is the front one's
	if bar != null and not bar.off:
		if not await _break(bar): return
	if not await _way(q.at, 1.2): return
	if q.has("c"):
		await use(q.c.label)
		await secs(0.7)
		return
	if not await _opens(q.at): return
	if not await use("Take " + RaidLoot.GREAT[q.g.k].n): return
	await secs(0.3)
	if not await _way(Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z), 3.0): return
	await use("Stow")
	await secs(0.3)

## Through the wall round it, if there is one and its gates are shut: over where it has fallen down and then the gate from within, or straight through the gate.
func _inside(to: Vector2) -> bool:
	var at := Vector2(h().p.x, h().p.z)
	var gate: Variant = null
	for b: Dictionary in WaysIn.bars:
		if b.kind == "gate" and WaysIn.out_of(b, at.x, at.y) * WaysIn.out_of(b, g.x, g.y) < 0.0 and (gate == null or at.distance_to(Vector2(b.x, b.z)) < at.distance_to(Vector2(gate.x, gate.z))): gate = b
	if gate == null or not Wits.net.path(at, WaysIn.by(gate, 0.0, -1.2)).is_empty(): return true
	var low: Array = RaidWall.lows.filter(func(q: Dictionary) -> bool: return q.a.distance_to(g) < 90.0)
	var wet: Array = RaidWall.grates.filter(func(q: Dictionary) -> bool: return Vector2(q.x, q.z).distance_to(g) < 100.0)
	if manner != "bold" and low.is_empty() and (Raid.roused < 0.0 or main.args.has("via")):
		var can := ["rope", "rope"] if Hook.has() else []      # by the way asked for, or one of those there are
		if wet.size(): can.append("water")
		if WaysIn.bars.any(func(b: Dictionary) -> bool: return b.get("small", false)): can.append("small")
		can.shuffle()
		if main.args.has("via"): can = [main.args.via]
		for v: String in can:
			var ok := false
			match v:
				"water": ok = await _swims(wet[0])
				"rope": ok = await _over()
				"small": ok = await _break(WaysIn.bars.filter(func(b: Dictionary) -> bool: return b.get("small", false))[0])
				"burn": ok = await _burns(gate)
			if ok:
				via = v
				say("in by %s: at %.1f, %.1f after %.0f s%s" % [{"water": "the water gate", "rope": "the rope", "small": "the small gate", "burn": "the burnt gate"}[v], h().p.x - g.x, h().p.z - g.y, secs_played, "" if Raid.roused < 0.0 else ", heard"])
				if Fellow.standing().size() and WaysIn.bars.has(gate) and await _way(WaysIn.by(gate, 0.0, -1.2), 0.6): await use("Open the gate")
				return true
			if Raid.roused >= 0.0 or h().down: break
		if main.args.has("via") and via == "" and int(_tried.get("via", 0)) < 4:      # beaten off or seen on the way: once more, when it is quieter
			_tried.via = int(_tried.get("via", 0)) + 1
			return false
	if manner != "bold" and low.size() and (Raid.roused < 0.0 or Fellow.standing().size() < 2):      # once they are awake it is his men and the gate, not he alone among them
		var l: Dictionary = low[0]
		if not await _way(l.a, 0.6): return false
		for k in 4:
			look(l.b.x, l.b.y)
			key(KEY_W, true)
			await secs(0.15)
			key(KEY_SPACE, true)
			await step(2)
			key(KEY_SPACE, false)
			await secs(1.1)
			key(KEY_W, false)
			if not Wits.net.path(Vector2(h().p.x, h().p.z), WaysIn.by(gate, 0.0, -1.2)).is_empty(): break
		main.hands.sneak_on = Raid.roused < 0.0      # a leap has stood him upright
		say("over the low place: at %.1f, %.1f" % [h().p.x - g.x, h().p.z - g.y])
		if Fellow.standing().size():      # they come over after him, and he waits for them in the dark by the fence; then to the gate with them behind him
			Fellow.tell("with")
			await until(func() -> bool: return Raid.roused >= 0.0 or h().down or Fellow.standing().all(func(f: Fellow) -> bool: return f._leap.is_empty() and not Wits.net.path(f.here(), WaysIn.by(gate, 0.0, -1.2)).is_empty()), 30.0)
			say("%d of %d of his men are over after him" % [Fellow.standing().filter(func(f: Fellow) -> bool: return not Wits.net.path(f.here(), WaysIn.by(gate, 0.0, -1.2)).is_empty()).size(), Fellow.standing().size()])
			via = "low"
			if Fellow.standing().any(func(f: Fellow) -> bool: return Wits.net.path(f.here(), WaysIn.by(gate, 0.0, -1.2)).is_empty()) and await _way(WaysIn.by(gate, 0.0, -1.2), 0.6): await use("Open the gate")      # for those who did not get over
		return true
	if not await _break(gate): return false
	via = "main"
	say("in by the main gate, broken: after %.0f s" % secs_played)
	return true

## A way from here to the ship: the nearest gate opened from within if they are shut. back: then he goes back to where he was.
func _opens(back: Vector2) -> bool:
	var at := Vector2(h().p.x, h().p.z)
	var ship := Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z)
	if not Wits.net.path(at, ship).is_empty(): return true
	var L := WaysIn.bars.filter(func(b: Dictionary) -> bool: return b.kind == "gate" and not Wits.net.path(at, WaysIn.by(b, 0.0, -1.2)).is_empty())
	L.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return at.distance_to(Vector2(a.x, a.z)) < at.distance_to(Vector2(b.x, b.z)))
	for b: Dictionary in L:
		if not await _way(WaysIn.by(b, 0.0, -1.2), 0.6): continue
		look(b.x, b.z)
		await step(2)
		if await use("Open the gate"): return back == Vector2.INF or await _way(back, 1.2)
	return false

## Over the wall by his rope, at the beam where nobody stands near and the way there is short: up, over the edge, and down within by the rope, the ladder or a leap. quiet false: out again, up the ladder of a step.
func _over(quiet := true) -> bool:
	var at := Vector2(h().p.x, h().p.z)
	var mine: int = Wits.net.part(Wits.net.beside(at.x, at.y))
	var L := []
	for s: Dictionary in Hook.spots:
		var c := Vector2(s.o.x, s.o.z)
		if c.distance_to(g) > 112.0 or not quiet and not s.wood: continue
		var f := Hook._foot(s, "out")
		var p: Vector2 = Vector2(f.x, f.z) - s.u * 1.0 if quiet else c + s.u * 3.6 + s.u.orthogonal() * -1.25
		var k: int = Wits.net.near(p.x, p.y, 1.5)
		if k < 0 or Wits.net.part(k) != mine: continue
		var alone := 60.0
		for m: RaidMen in Raid.men: alone = minf(alone, m.here().distance_to(p))
		if alone > (11.0 if quiet else 5.0): L.append([at.distance_to(p) - alone * 2.0, Wits.net.place(k), s])
	L.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for q: Array in L.slice(0, 3):
		var s: Dictionary = q[2]
		if not await _way(q[1], 0.4): continue
		if quiet:
			look(s.o.x, s.o.z)
			await secs(0.4)
			if not await use("Throw the hook") and not await use("Climb the rope"): continue
			if not await until(func() -> bool: return Hook.on.is_empty() or Hook.on.how == "hang", 16.0) or Hook.on.is_empty(): return false
			await pic("on_the_rope", {"dist": 5.0})
			await secs(1.0)
			if not await use("Climb up"): return false
			await until(func() -> bool: return Hook.on.is_empty(), 12.0)
			if h().down or h().p.y < s.o.y - 0.5: return false
			if s.within != null:
				look(h().p.x + s.u.x * 5.0, h().p.z + s.u.y * 5.0)
				await secs(0.4)
				if await use("Climb down"): await until(func() -> bool: return Hook.on.is_empty(), 12.0)
			if h().p.y > s.o.y - 0.5: await _straight(Vector2(s.o.x, s.o.z) + s.u * 4.6, 0.6)
			await secs(0.6)
			return not h().down
		var up: Vector2 = Vector2(s.o.x, s.o.z) + s.u.orthogonal() * -1.25
		for to: Vector2 in [up + s.u * 1.0, Vector2(s.stand.x, s.stand.z)]: if not await _straight(to, 0.45): break
		if h().p.y < s.o.y - 0.5: continue
		look(s.o.x - s.u.x, s.o.z - s.u.y)
		await secs(0.3)
		if await use("Climb down"): await until(func() -> bool: return Hook.on.is_empty(), 12.0)
		return not h().down
	return false

## Fire laid at the gate; he stands off in the dark till it falls.
func _burns(d: Dictionary) -> bool:
	if not await _way(WaysIn.by(d, 0.0, 1.05), 0.5): return false
	look(d.x, d.z)
	key(KEY_T, true)
	await step(2)
	key(KEY_T, false)
	await secs(0.8)
	if not await use("Set fire to the gate"): return false
	await secs(1.0)
	await _way(WaysIn.by(d, 7.0, 17.0), 1.5)
	look(d.x, d.z)
	await until(func() -> bool: return d.off or d.get("burns", 0.0) > 24.0, 60.0)
	await pic("gate_burns", {"dist": 5.0})
	await until(func() -> bool: return d.off, 60.0)
	await secs(2.0)
	return d.off

var via := ""

## Along the shore to where the water goes in under the wall, through, and on land inside.
func _swims(w: Dictionary) -> bool:
	var from: Vector2 = WaysIn.by(w, 0.0, 16.0)
	var k: int = Wits.net.near(from.x, from.y, 30.0)
	if k < 0 or not await _way(Wits.net.place(k), 1.0): return false
	var s: Array = RaidSite.P.slip
	for to: Vector2 in [from, WaysIn.by(w, 0.0, 6.0), WaysIn.by(w, 0.0, -7.0), g + Vector2(s[0], s[1]), g + Vector2(s[2], s[3])]:
		if not await _straight(to, 1.0): return false
	return true

func _straight(to: Vector2, near_: float) -> bool:
	var t := 0.0
	key(KEY_W, true)
	while t < 25.0 and dist(to.x, to.y) > near_ and not h().down:
		look(to.x, to.y)
		if manner != "bold" and Raid.roused < 0.0 and not h().swim: main.hands.sneak_on = true
		await step(1)
		t += F
	key(KEY_W, false)
	return dist(to.x, to.y) <= near_ + 0.1

func _break(d: Dictionary) -> bool:
	var s := 1.0
	if not await _way(WaysIn.by(d, 0.0, s * 1.05), 0.5): return false
	if manner != "bold" and (d.kind == "bar" or d.get("small", false)):      # a blade through the crack
		look(d.x, d.z)
		await step(2)
		if await use("Work the bar up"): await secs(3.6 if d.kind == "bar" else 6.9)
		if d.off: return true
	if Fellow.standing().size() >= 2 and Fellow.order.k != "door":
		look(d.x, d.z)
		Fellow.tell("door")
	Play.S.hand = 1
	Play.wear()
	for i in 60:
		if d.off or _hot(9.0) or h().down: break
		look(d.x, d.z)
		if dist(d.x, d.z) > 1.8:
			if not await _way(WaysIn.by(d, 0.0, s * 1.05), 0.5): break
		click()
		await secs(0.55)
	Play.S.hand = 0
	Play.wear()
	return d.off

## As somebody goes who has eyes: round those who stand watch, as long as nobody knows of him. Near a post is dear, before its face dearer.
func _by_dark(to: Vector2) -> PackedVector2Array:
	var N: Net = Wits.net
	var from := Vector2(h().p.x, h().p.z)
	if manner == "bold" or Raid.roused >= 0.0: return N.path(from, to)
	var s := N.beside(from.x, from.y)
	var e := N.beside(to.x, to.y)
	if s < 0 or e < 0 or N.part(s) != N.part(e): return PackedVector2Array()
	var was := {}
	var far: float = 14.0 if Sky3.now.night > 0.5 else 26.0
	for m: RaidMen in Raid.men:
		if not m.b.alive or m.mood == "asleep": continue
		var c := m.here()
		if c.distance_to(to) < 4.0: continue
		var n := int(far / Net.C)
		for i in range(-n, n + 1):
			for j in range(-n, n + 1):
				var k := N.at(c.x + i * Net.C, c.y + j * Net.C)
				if k < 0 or N.free[k] == 0: continue
				var o := N.place(k) - c
				var l := o.length()
				if l > far: continue
				var dear := 6.0 * (1.0 - l / far) * (3.0 if absf(angle_difference(m.b.yaw, atan2(o.x, o.y))) < 1.2 else 1.0)
				var id := Vector2i(k % N.w, k / N.w)
				if not was.has(id): was[id] = N.grid.get_point_weight_scale(id)
				N.grid.set_point_weight_scale(id, N.grid.get_point_weight_scale(id) + dear)
	var o := PackedVector2Array()
	var L := N.grid.get_id_path(Vector2i(s % N.w, s / N.w), Vector2i(e % N.w, e / N.w))
	for i in L.size(): if i % 3 == 0 or i == L.size() - 1: o.append(N.place(L[i].x + L[i].y * N.w))
	for id: Vector2i in was: N.grid.set_point_weight_scale(id, was[id])
	return o

## There, unless something comes between. False: he did not come there.
func _way(to: Vector2, near_: float) -> bool:
	var t := 0.0
	var way: PackedVector2Array = _by_dark(to)
	if way.is_empty() and dist(to.x, to.y) > 2.0:
		got_stuck += 1
		say("no way from %.0f, %.0f to %.0f, %.0f" % [h().p.x - g.x, h().p.z - g.y, to.x - g.x, to.y - g.y])
		return false
	var i: int = Wits.net.begins(way, Vector2(h().p.x, h().p.z))
	var stood := 0.0
	var was := Vector2(h().p.x, h().p.z)
	var from := was
	for k in [KEY_S, KEY_A, KEY_D, KEY_W]: key(k, false)      # he fell with them held, or was pushed out of a fight
	key(KEY_W, true)
	if manner != "bold" and Raid.roused < 0.0 and RaidLoot.held() == null: main.hands.sneak_on = true
	while t < 100.0 and Raid.here != "":
		var at := Vector2(h().p.x, h().p.z)
		if at.distance_to(to) < near_ or h().down or _hot(13.0 if RaidLoot.held() == null else 6.0): break
		if manner != "bold" and Raid.roused < 0.0 and RaidLoot.held() == null:
			var m: Variant = _in_the_way(to)
			if m != null:
				key(KEY_W, false)
				await _quietly(m)
				key(KEY_W, true)
				way = _by_dark(to)
				i = 1
		while i < way.size() and Wits.net.passed(way, i, at): i += 1
		var next: Vector2 = way[i] if i < way.size() else to
		look(next.x, next.y)
		await step(1)
		t += F
		if at.distance_to(was) > 0.4:
			was = at
			stood = 0.0
		else: stood += F
		if stood > 2.0:
			stood = 0.0
			got_stuck += 1
			if got_stuck < 9: _why(to, way, i)
			key(KEY_SPACE, true)
			await step(2)
			key(KEY_SPACE, false)
			key(KEY_W, false)      # who falls and wakes lets go of his keys
			key(KEY_W, true)
			way = Wits.net.path(Vector2(h().p.x, h().p.z), to)
			i = Wits.net.begins(way, Vector2(h().p.x, h().p.z))
	key(KEY_W, false)
	return dist(to.x, to.y) < near_ + 0.1

# ---------------------------------------------------------------- the silent part

var _left_alone := {}
## A man who knows nothing and is near where he goes.
func _in_the_way(to: Vector2) -> Variant:
	for m: RaidMen in Raid.men:
		if m is RaidDog or not m.fights() or m.tower or m.mood in ["yields", "flees"] or int(_left_alone.get(m, 0)) > 2: continue
		if m.b.p.distance_to(h().p) < 13.0 and (m.here().distance_to(to) < 11.0 or m.b.p.distance_to(h().p) < 8.0): return m
	return null

func _quietly(m: RaidMen) -> void:
	_left_alone[m] = int(_left_alone.get(m, 0)) + 1
	var t := 0.0
	while t < 25.0 and is_instance_valid(m.b) and m.b.alive and Raid.roused < 0.0 and not h().down:
		var d := dist(m.b.p.x, m.b.p.z)
		var behind := m.mood == "asleep" or absf(angle_difference(m.b.yaw, atan2(h().p.x - m.b.p.x, h().p.z - m.b.p.z))) > 1.75
		look(m.b.p.x, m.b.p.z)
		if d < 1.5:
			key(KEY_W, false)
			click()
			await secs(0.5)
			t += 0.5
			continue
		key(KEY_W, behind or d > 11.0)
		await step(1)
		t += F
	key(KEY_W, false)

# ---------------------------------------------------------------- when it is loud

var _cant := {}      # whom he cannot come at just now: {who: until when}
func _hot(far: float) -> bool:
	return Raid.men.any(func(m: RaidMen) -> bool: return _cant.get(m, 0.0) < secs_played and m.mood == "roused" and m.fights() and not m.tower and m.b.p.distance_to(h().p) < far)

func _foes(far: float) -> Array:
	var L := Raid.men.filter(func(m: RaidMen) -> bool: return _cant.get(m, 0.0) < secs_played and m.mood == "roused" and m.fights() and not m.tower and m.b.p.distance_to(h().p) < far)
	L.sort_custom(func(a: RaidMen, b: RaidMen) -> bool: return a.b.p.distance_to(h().p) < b.b.p.distance_to(h().p))
	return L

## True: something was at him, and he has dealt with it or run from it.
func _danger() -> bool:
	if not _hot(13.0): return false
	if RaidLoot.held() != null: RaidLoot.set_down()
	main.hands.sneak_on = false
	Play.S.hand = 0
	Play.wear()
	var ours := Fellow.standing().size()
	if ours and Fellow.order.k != "charge": Fellow.tell("charge")
	var t := 0.0
	var behind := 0.0
	while t < 90.0 and Raid.here != "":
		var L := _foes(18.0)
		if L.is_empty() or h().down: break
		var hurt: bool = Play.S.hp < Play.max_hp() * (0.45 if manner == "careful" else 0.2)
		if Play.S.hp < Play.max_hp() * 0.7 and secs_played > _ate + 14.0 and L[0].b.p.distance_to(h().p) > 2.6:      # a bite of what he has in his sixth place
			_ate = secs_played
			key(KEY_6, true)
			await step(2)
			key(KEY_6, false)
		if hurt and Fellow.standing().size() >= L.size() and _back < 9:      # his men hold them: he steps out of it and gets his breath back
			_back += 1
			await _draws_back()
			t += 8.0
			continue
		if manner != "greedy" and (hurt or L.size() > 3 + Fellow.standing().size() * 2) and dist(RaidLoot.ship.at.x, RaidLoot.ship.at.z) < 140.0:
			await _off(false)
			return true
		var q: Vector3 = L[0].b.p
		if Houses.between(h().p.x, h().p.z, q.x, q.z, h().p.y):      # a wall between them: round by the door
			var way: PackedVector2Array = Wits.net.path(Vector2(h().p.x, h().p.z), Vector2(q.x, q.z))
			behind += F * 6
			if way.size() < 2 or behind > 12.0:
				_cant[L[0]] = secs_played + 25.0
				behind = 0.0
				continue
			look(way[1].x, way[1].y)
			key(KEY_W, true)
			await step(6)
			t += F * 6
			continue
		behind = 0.0
		await _blow(L)
		t += F * 3
		fights += F * 3
	button(MOUSE_BUTTON_RIGHT, false)
	key(KEY_W, false)
	key(KEY_S, false)
	main.hands.sneak_on = manner != "bold" and Raid.roused < 0.0
	return true

var hurt_ := 0.0                  ## all he has lost of his health, first and last
var _hp_ := 100.0
var _ate := -99.0
var _back := 0
func _draws_back() -> void:
	button(MOUSE_BUTTON_RIGHT, false)
	var at := Vector2(h().p.x, h().p.z)
	var way: PackedVector2Array = Wits.net.path(at, Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z))
	var near_ := _foes(18.0)
	if way.size() < 2 and near_.size():      # the gate is shut behind him: away from the nearest of them, round his own men
		for a: float in [0.0, 0.7, -0.7, 1.4, -1.4]:
			var u: Vector2 = (at - Vector2(near_[0].b.p.x, near_[0].b.p.z)).normalized().rotated(a) * 15.0
			way = Wits.net.path(at, at + u)
			if way.size() > 1: break
	var i := 1
	var t := 0.0
	key(KEY_W, true)
	while t < 4.0 and i < way.size() and not h().down:
		while i < way.size() - 1 and Wits.net.passed(way, i, Vector2(h().p.x, h().p.z)): i += 1
		look(way[i].x, way[i].y)
		await step(1)
		t += F
	key(KEY_W, false)
	while t < 9.0 and not h().down and not _hot(4.0):
		await step(6)
		t += F * 6

var _guards := false
## A tenth of a second of a fight, as somebody plays who has done it a while and is no master of it.
func _blow(L: Array) -> void:
	var b: Foe = L[0].b
	var d := dist(b.p.x, b.p.z)
	look(b.p.x, b.p.z)
	var strikes := L.any(func(m: RaidMen) -> bool: return (m.b.st == "wind" and m.b.t < 0.42 or m.b.st == "strike") and m.foe is Hero and dist(m.b.p.x, m.b.p.z) < 3.2)
	var ready_: bool = _alert(L)
	if strikes and ready_ != _guards or not strikes and _guards:
		_guards = strikes and ready_
		button(MOUSE_BUTTON_RIGHT, _guards)
	key(KEY_W, d > 1.9 and not _guards)
	key(KEY_S, L.size() > 2 and d < 1.6 and not _guards)
	if not _guards and d < 2.3 and Play.S.st > 16.0:
		if b.up > 0.0 and b.K.has("block"):
			if randf() < 0.25:      # his shield is up: he bashes it aside, with guard and strike together
				button(MOUSE_BUTTON_RIGHT, true)
				await step(2)
				click()
				await step(4)
				button(MOUSE_BUTTON_RIGHT, false)
		elif randf() < 0.5: click()
	await step(3)

var _sees := {}
## Three blows of four he sees coming.
func _alert(L: Array) -> bool:
	for m: RaidMen in L:
		if m.b.st == "wind" and not _sees.has(m): _sees[m] = randf() < 0.75
		elif m.b.st != "wind" and m.b.st != "strike": _sees.erase(m)
	return _sees.values().any(func(q: bool) -> bool: return q)

## To the ship, and away.
func _off(for_good := true) -> void:
	_what = "away" if for_good else "back to the ship"
	button(MOUSE_BUTTON_RIGHT, false)
	main.hands.sneak_on = false
	if Fellow.crew.size(): Fellow.tell("ship")
	if not await _opens(Vector2.INF): await _over(false)
	var to := Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z)
	key(KEY_SHIFT, true)
	key(KEY_W, true)
	var way: PackedVector2Array = Wits.net.path(Vector2(h().p.x, h().p.z), to)
	var i := 1
	var t := 0.0
	while t < 90.0 and Raid.here != "" and not h().down and dist(to.x, to.y) > 2.5:
		var at := Vector2(h().p.x, h().p.z)
		while i < way.size() and Wits.net.passed(way, i, at): i += 1
		var next: Vector2 = way[i] if i < way.size() else to
		look(next.x, next.y)
		await step(1)
		t += F
	key(KEY_W, false)
	key(KEY_SHIFT, false)
	if h().down or Raid.here == "": return
	for k in 14:      # those of his who are on their way
		if Fellow.standing().all(func(f: Fellow) -> bool: return f.b.p.distance_to(RaidLoot.ship.at) < 9.0) or _hot(5.0) and Play.S.hp < 30.0: break
		await secs(1.0)
		if h().down: return
	if not for_good:      # he ran because he was hurt; from the ship he looks back, and if his men have won, or nobody has come after him, he goes up again when he has eaten
		var left := Raid.fighters().filter(func(m: RaidMen) -> bool: return m.mood != "yields" and m.mood != "flees").size()
		if Fellow.standing().size() >= 2 and Fellow.standing().size() >= _foes(30.0).size() and _hot(30.0):      # they have come after him: it is settled here, with the ship at his back
			Fellow.tell("charge")
			await until(func() -> bool: return not _hot(30.0) or h().down or Fellow.standing().size() < 2 or Play.S.hp < 25.0 and _hot(4.0), 60.0)
			if h().down: return
			left = Raid.fighters().filter(func(m: RaidMen) -> bool: return m.mood != "yields" and m.mood != "flees").size()
		if not _hot(26.0) and Fellow.standing().size() >= maxi(2, left) and _again < 3:
			_again += 1
			_ate = secs_played
			key(KEY_6, true)
			await step(2)
			key(KEY_6, false)
			Fellow.tell("with")
			await until(func() -> bool: return _hot(16.0) or Play.S.hp > Play.max_hp() * 0.8, 40.0)
			return
	Raid.away()
