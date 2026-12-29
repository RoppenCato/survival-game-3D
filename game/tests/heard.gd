extends "res://tests/play1.gd"
## What is heard, scene by scene, with nothing sounding:   sh tools/play.sh heard shore,tree C:/folder     (all: sh studios/sound/tools/heard.sh)
## `Snd` writes down every sound it is asked for, how loud and from how far, and decides the place's own sounds and the music as in play. Each scene
## says what must be heard, what must not, and which music; then no sound may come so often that it tires him (MOST).
## The whole list goes to C:/folder/heard_<scene>.json; studios/sound/tools/heard.py makes a table of it, with how loud each is at his ear.

const SCENES := ["shore", "wood", "tree", "boar", "bow", "swim", "build", "fire", "house", "village", "rowing", "sailing", "ships", "cavern", "critters", "storm", "rite", "layers", "places", "wolves", "start", "trunk", "farm", "snow", "frozen", "shadow"]

## The most of one sound in any five seconds, unless told here. (His own blows and steps are as many as he makes them.)
const MOST := {"": 6, "step": 22, "crackle": 40, "chop": 9, "lay": 10, "oar": 6, "drip": 12, "pop": 8, "hit": 12, "wolf": 9, "swish": 14, "spear": 14, "tap": 12, "block": 9, "drop": 8, "hitshield": 9, "splash": 9, "thud": 10, "boar": 9, "tell": 8, "big": 8, "rat": 14, "dog": 10, "bush": 8}      # a falling tree makes those it meets rustle, six or seven; two dogs meet a stranger, each barks once in 1 to 1.9 s; a blow is several at once, each of three wolves gives its warning, and two rats may run at once

var from := 0.0
var scene := ""
var songs := []

func play() -> void:
	Play.chapter_one()
	await step(5)
	await idle(8.0)
	var t0 := Time.get_ticks_usec()
	for i in 100: Ears._round(h())
	say("what is round him costs %.2f ms, five times a second" % ((Time.get_ticks_usec() - t0) / 100000.0))
	Snd.logging = true
	var kit: Array = Play.S.slots.duplicate(true)
	for p: String in String(main.args.get("only", ",".join(SCENES))).split(","):
		say("== " + p)
		scene = p
		Play.S.slots = kit.duplicate(true)
		Play.S.hand = 0
		Play.S.hp = Play.max_hp()
		Play.S.away = false
		Play.S.aboard = 0
		h().fixed = null
		Play.wear()
		Sky3.set_kind("clear")
		if Sky3.season != "summer":
			Play.S.season = "summer"
			Sky3.set_season("summer", true)
		await call("_" + p)
	Snd.logging = false

func step(n := 1) -> void:
	for i in n:
		await super.step(1)
		if Snd.logging: Snd.it.run(F)

## From here on it counts: what went before was only getting there.
func begin() -> void:
	await secs(1.0)
	Snd.log.clear()
	songs = [Snd.it.where()]
	from = Snd.it.now

## must: sounds that must have been asked for ("a|b": either); never: that must not; beds: that must go on; music: which song's place holds at the end or came by.
func heard(must: Array, never := [], beds := [], music := "") -> void:
	var long: float = Snd.it.now - from
	var by := {}
	var answers := {}
	for e: Array in Snd.log:
		if e[2] == "music":
			songs.append(e[1])
			continue
		if e[2] == "echo":      # the rock's answer to a sound that is counted already
			answers[e[1]] = answers.get(e[1], 0) + 1
			continue
		if not by.has(e[1]): by[e[1]] = []
		by[e[1]].append(e)
	for m: String in must:
		var n := 0
		for k: String in m.split("|"): n += by.get(k, []).size()
		if n == 0: say("!! %s: never heard: %s" % [scene, m])
	for m: String in never:
		if by.has(m): say("!! %s: heard, and should not be: %s, %d times" % [scene, m, by[m].size()])
	for m: String in beds:
		if Snd.it.on_now.get(m, 0.0) < 0.002: say("!! %s: does not go on: %s" % [scene, m])
	if "fight" in songs and not Snd.FIGHT_MUSIC: say("!! %s: music for a fight: %s" % [scene, songs])
	if music and not music in songs: say("!! %s: the music was %s, not %s" % [scene, songs, music])
	for k: String in by:
		var L: Array = by[k]
		var most: int = MOST.get(k.get_slice("_", 0), MOST[""])
		for i in L.size() - most:
			if L[i + most][0] - L[i][0] < 5.0:
				say("!! %s: too often: %s, more than %d in five seconds" % [scene, k, most])
				break
		for i in range(1, L.size()):      # the same twice in one moment, from the same place
			if L[i][0] - L[i - 1][0] < 0.02 and absf(L[i][4] - L[i - 1][4]) < 0.3:
				say("!! %s: doubled: %s" % [scene, k])
				break
	var names := by.keys()
	names.sort_custom(func(a, b): return by[a].size() > by[b].size())
	say("%s, %.0f s, music %s: %s" % [scene, long, songs, ", ".join(names.map(func(k): return "%s %d" % [k, by[k].size()]))])
	if answers: say("   answered by the rock: %s" % answers)
	var going := {}
	for k: String in Snd.it.on_now:
		if Snd.it.on_now[k] >= 0.0005: going[k] = snappedf(Snd.it.on_now[k], 0.0001)
	say("   goes on: %s" % going)
	if out:
		var f := FileAccess.open("%s/heard_%s.json" % [out, scene], FileAccess.WRITE)
		f.store_string(JSON.stringify({"scene": scene, "secs": long, "music": songs, "beds": going, "env": Snd.it.env.duplicate().merged({"trees_at": Snd.it.env.trees_at.size()}, true),
			"log": Snd.log.map(func(e): return [snappedf(e[0] - from, 0.01), e[1], e[2], snappedf(e[3], 0.0001), snappedf(e[4], 0.1), snappedf(e[5], 0.01)])}))

# ---- the scenes ----

## Along the starter island's beach: standing, then a run.
func _shore() -> void:
	await _hour(10.0)
	var w: Vector3 = main.wake
	await tp(w.x, w.z)
	await begin()
	await secs(20.0)
	for q in [[6.0, 0.6], [10.0, 0.6]]:
		var o := Vector2(Land.coast(h().p.x + 2.0, h().p.z) - Land.coast(h().p.x - 2.0, h().p.z), Land.coast(h().p.x, h().p.z + 2.0) - Land.coast(h().p.x, h().p.z - 2.0)).normalized()
		main.view.yaw = atan2(-o.y, o.x)
		key(KEY_W)
		await secs(q[0])
		key(KEY_W, false)
	await heard(["wave", "step_sand|step_wetsand", "gull|tit|warbler|blackbird|finch|sparrow|crow"], ["owl", "cricket", "cuckoo", "lap"], ["wash", "wind"], "day")

## Through the wood by day, at a run and through what grows there.
func _wood() -> void:
	await _hour(9.0)
	await tp(-40.0, -10.0)
	await begin()
	for a in [0.0, 1.6, 3.2, 4.7]:
		main.view.yaw = a
		key(KEY_W)
		await secs(9.0)
		key(KEY_W, false)
		await secs(3.0)
	await heard(["step_grass", "bush", "tit|warbler|blackbird|finch|sparrow|pecker|crow"], ["owl", "cricket"], ["leaves", "wind"], "day")

func _tree() -> void:
	await _hour(12.0)
	await tp(-30.0, 10.0)
	await begin()
	await wood(Play.count("wood") + 4, "wood", "", 0.0)
	await heard(["swish", "chop", "creaktree", "crack", "fall", "crash", "lay"], ["creak"])

func _boar() -> void:
	await _hour(12.0)
	var home: Array = Beasts.HOMES.boar[0]
	var at := Beasts.open_ground(home[0], home[1])
	for i in 16:      # level with it
		var o := Vector2(sin(i * 0.4), cos(i * 0.4)) * 6.0
		await tp(at.x + o.x, at.y + o.y)
		if absf(h().p.y - Land.height(at.x, at.y)) < 1.2 and dist(Beasts.YARD_AT.x, Beasts.YARD_AT.y) > 32.0: break
	var b = Beasts.make("boar", at.x, at.y, {"once": true, "den": [[at.x, at.y]]})
	b.grudge = 30.0
	await begin()
	var t := 0.0
	await hand("woodSword")
	while b.alive and t < 60.0:      # as he would: after it, and out of its way with the guard up
		look(b.x, b.z)
		button(MOUSE_BUTTON_RIGHT, b.st == "charge" and b.d < 3.0)
		key(KEY_W, b.d > 1.9 and not b.st in ["charge", "warn"])
		if b.d < 2.1 and b.st != "charge" and h().one.is_empty(): click()
		if Play.S.hp < 40.0: Play.S.hp = 100.0
		await step()
		t += F
	button(MOUSE_BUTTON_RIGHT, false)
	key(KEY_W, false)
	want(not b.alive, "the boar is dead after %.0f s (%s at %.1f m, %s)" % [t, b.st, b.d, b.p])
	await secs(9.0)
	want(not Snd.it.hunted, "and nothing is after him any more")
	await heard(["tell|tell_boar", "boar", "swish", "hit|big", "thud"], [], [], "day")

func _bow() -> void:
	await _hour(12.0)
	await tp(-30.0, 10.0)
	await hand("bow")
	var tree = near(func(g): return g.k == "tree")[0]
	await tp(tree.x + 9.0, tree.z, tree.x, tree.z)
	await begin()
	for i in 4:
		button(MOUSE_BUTTON_RIGHT)
		for k in 50:
			var c: Vector3 = main.cam.global_position
			var to := Vector3(tree.x, tree.y + (1.2 if i % 2 else 0.05), tree.z + (0.0 if i % 2 else 2.0)) - c
			main.view.yaw = atan2(to.x, to.z)
			main.view.pitch = atan2(-to.y, Vector2(to.x, to.z).length())
			await step()
		click()
		await secs(1.0)
		button(MOUSE_BUTTON_RIGHT, false)
		await secs(0.5)
	var d = Beasts.make("deer", h().p.x + 8.0, h().p.z, {"once": true})
	d.hurt(5.0, h().p, 1.0)
	await secs(3.0)
	await heard(["bowdraw", "shoot", "stick_wood|stick_ground|stick_flesh|arrow", "deer"], ["creak", "chop"], [], "day")

func _swim() -> void:
	await _hour(12.0)
	var w: Vector3 = main.wake
	var o := Vector2.ZERO
	for r in 60:      # out from the wake till he swims
		o = Vector2(Land.coast(w.x + 2.0, w.z) - Land.coast(w.x - 2.0, w.z), Land.coast(w.x, w.z + 2.0) - Land.coast(w.x, w.z - 2.0)).normalized()
		if Land.height(w.x, w.z) < -1.6: break
		w -= Vector3(o.x, 0, o.y)
	await tp(w.x, w.z)
	await begin()
	main.view.yaw = atan2(-o.x, -o.y) + PI * 0.5
	key(KEY_W)
	await secs(12.0)
	key(KEY_W, false)
	await heard(["swim"], ["step_sand"], ["wash"], "day")

## Two walls and a floor, one taken up again, and the floor's fall.
func _build() -> void:
	await _hour(12.0)
	var at := _ground_near(-9.0, 31.0)
	await tp(at.x, at.y + 3.0, at.x, at.y)
	await begin()
	var P := []
	for k in 3:
		var p = Build.place("floor", at.x + k * 2.0, Land.height(at.x, at.y) + 0.2, at.y, 0.0)
		Builder.knock("floor", 1.0)
		P.append(p)
		await secs(0.8)
	Builder.take_away(P[2])
	await secs(1.0)
	Builder.fell(P[1], 5.0, true, false)
	Builder.fell(P[1], 1.0, false, false)
	await secs(2.0)
	for p in [P[0], P[1]]: Build.take(p)
	await heard(["chop", "unlay", "tumble"], [])

func _ground_near(x: float, z: float) -> Vector2:
	var q = Village.free_spot(x, z, 2.0, 3.0, 30.0)
	return Vector2(q.x, q.z) if q else Vector2(x, z)

## An evening by the steading's fire, then the night.
func _fire() -> void:
	await _hour(22.6)
	var f: Dictionary = Things.fire
	await tp(f.x + 1.8, f.z + 0.5, f.x, f.z)
	await secs(6.0)
	await begin()
	await secs(70.0)
	await heard(["crackle", "pop", "cricket", "owl"], ["tit", "finch", "blackbird", "cuckoo", "gull"], ["fire", "wind"], "night")

## In Arnor's house in the rain, and out of it: the walls shut the weather out.
func _house() -> void:
	await _hour(12.0)
	Sky3.set_kind("rain")
	await tp(0.0, 33.0)
	await secs(6.0)
	await begin()
	await secs(4.0)
	want(Snd.it.env.inside == 0.0, "in the open: %.2f" % Snd.it.env.inside)
	var r: Dictionary = Houses.rooms.filter(func(q): return q.l == 1)[0]
	await tp((r.x0 + r.x1) / 2.0, (r.z0 + r.z1) / 2.0)
	await secs(8.0)
	want(Snd.it.env.inside == 1.0 and Snd.it.within == 1.0, "within walls: %.2f" % Snd.it.env.inside)
	await heard(["crackle"], ["cuckoo"], ["fire", "wind"])

func _village() -> void:
	await _hour(10.0)
	await tp(340.0, 40.0, 378.0, 107.0)
	await secs(3.0)
	want(Snd.it.where() == "day", "outside it: " + Snd.it.where())
	await tp(378.0, 122.0, 378.0, 107.0)
	await secs(4.0)
	await begin()
	await secs(12.0)
	key(KEY_W)
	await secs(4.0)
	key(KEY_W, false)
	await secs(15.0)
	want(Snd.it.where() == "village", "in it: " + Snd.it.where())
	# to and fro over its edge: the song stays
	var box: Array = Village.places[0].box
	for i in 6:
		await tp(box[2] + (8.0 if i % 2 else -4.0), 110.0)
		await secs(1.0)
	want(songs.size() + Snd.log.filter(func(e): return e[2] == "music").size() <= 2, "it does not flip at the edge")
	await heard(["step_grass|step_gravel|step_sand", "tit|warbler|blackbird|finch|sparrow|crow|gull"], ["owl", "cricket"], ["wind"], "village")

func _rowing() -> void:
	await _hour(11.0)
	if Boat.at() == null: Boat.ready()
	var b = Boat.at()
	if not want(b != null, "there is a boat"): return
	await tp(b.x + 1.0, b.z + 1.0)
	await begin()
	Boat.board()
	await secs(2.0)
	key(KEY_W)
	for i in 40:
		await secs(1.0)
		var goal := _open_way(b)
		var d := wrapf(goal - b.yaw, -PI, PI)
		key(KEY_A, d > 0.2)
		key(KEY_D, d < -0.2)
	key(KEY_W, false)
	key(KEY_A, false)
	key(KEY_D, false)
	await secs(3.0)
	say("   %.0f m from land" % -Land.coast(b.x, b.z))
	await heard(["jump", "shove", "oar", "slap", "wave"], ["step_sand"], ["hull_small", "wind"], "sea")

func _sailing() -> void:
	await _hour(11.0)
	Play.S.q = "done"
	Play.S.held.l_ship = 1
	Play.S.held.l_sail = 1
	Ch1.c().ship = {"n": 3, "x": 372.0, "z": -5.0, "yaw": 2.6}
	Ship.it._afloat()
	var b := Ship.at()
	b.x = 420.0
	b.z = -230.0
	while Land.coast(b.x, b.z) > -40.0 and b.z > -400.0: b.z -= 10.0
	b.yaw = _open_way(b)
	await tp(b.x + 1.0, b.z)
	Ship.board()
	await secs(4.0)
	say("   %.0f m from land" % -Land.coast(b.x, b.z))
	await begin()
	tap(KEY_W)
	await secs(4.0)
	tap(KEY_W)
	for i in 40:
		if Snd.it.where() == "sea": break
		await secs(1.0)
	await secs(5.0)
	Deep.send("whale")
	await secs(14.0)
	tap(KEY_S)
	await secs(6.0)
	say("   %.0f m from land" % -Land.coast(b.x, b.z))
	want(songs.size() > 0 and Snd.log.any(func(e): return e[1] == "deep"), "the deep's song came")
	await heard(["ship.sail", "ship.furl", "ship.creak", "slap"], ["oar", "hull_plunge"], ["hull_mid", "wind"], "sea")

## A small one with four men, a great one with thirty, by night in a hard wind: each has its own sounds, by her size and by how many row.
func _ships() -> void:
	await _hour(23.0)
	Sky3.set_kind("storm")
	for q: Array in [["faering", 4, "ship.stroke.4", "ship.sail.small", "ship_creak"], ["skeid", 30, "ship.stroke.30", "ship.sail.great", "ship.creak.great"]]:
		for r: Dictionary in Fleet.list().duplicate(): Fleet.forget(r)
		Ship.it._afloat()
		var r := Fleet.add(q[0])
		r.laid = Keels.DONE
		var at := Vector2(420.0, -230.0)
		while Land.coast(at.x, at.y) > -60.0 and at.y > -900.0: at.y -= 20.0
		r.merge({"x": at.x, "z": at.y, "yaw": 0.0}, true)
		var c := Ship.it._out(r)
		c.yaw = _open_way(c)
		Ship.hand(c)
		var F := Crew.folk(q[1], main)
		for f: Fig in F: f.visible = false
		Ship.crew(F)
		h().p = Vector3(c.x + float(c.M.B) * 0.5 + 0.5, 0.2, c.z)
		await begin()
		Ship.board(c)
		await until(func(): return h().fixed != null and not Hull.leaping() and Play.S.aboard == 3, 8.0)
		await secs(2.0)
		UI.shut()
		tap(KEY_W)
		await secs(12.0)
		var got: String = Snd.it._entry("sounds", "ship.stroke").key.get_slice("/", 1)
		say("   %s: %d men, %s, %.1f m/s, wind %.2f" % [q[0], c.men(), got, c.v, Sky3.now.wind])
		want(got.begins_with("ship.stroke.") and (int(got.get_slice(".", 2)) <= maxi(4, c.men())), "the oars by their number: %s for %d" % [got, c.men()])
		for i in 2:
			if UI.is_open() == "end": UI.shut()      # (far enough out the chapter closes)
			await secs(1.0)
			tap(KEY_W)
		await secs(11.0)
		UI.shut()
		for n: Array in [["ship.sail", q[3]], ["ship.creak", q[4]]]: want(Snd.it._entry("sounds", n[0]).key.get_slice("/", 1) == n[1], "%s is %s for her" % n)
		for i in 3:
			tap(KEY_S)
			await secs(1.0)
		say("   sail %d, oars %s, %.1f m/s, coast %.0f; open %s, aboard %d, leaps %s, hers %s" % [c.sail, c.rows, c.v, Land.coast(c.x, c.z), UI.is_open(), Play.S.aboard, Hull.leaping(), Ship.at() == c])
		await heard(["ship.stroke", "ship.sail", "ship.furl", "ship.shipoars", "ship.creak"] + (["hull_plunge"] if q[0] == "skeid" else ["ship.lantern"]), ["hull_dip"], ["hull_great" if q[0] == "skeid" else "hull_small", "wind"])
		Ship.crew([])
		Play.S.aboard = 0
		h().fixed = null
		Hull._way = null

## From the hillside in, through and out again, and home to Old Aslak: birds may sing before he goes in and after he is out, not between.
func _cavern() -> void:
	await begin()
	await _cave()
	var from_ := INF
	var to := INF
	for e: Array in Snd.log.filter(func(q): return q[2] == "music"):
		if e[1] == "cave":
			from_ = minf(from_, e[0])
			to = INF
		elif e[1] != "fight" and from_ < INF and to == INF: to = e[0]
	var under: Array = Snd.log.filter(func(q): return q[0] > from_ and q[0] < to)
	var open := {}
	for e: Array in under: if e[1] in ["blackbird", "tit", "warbler", "finch", "sparrow", "pecker", "crow", "gull", "raven", "cuckoo", "owl", "cricket", "wave"]: open[e[1]] = true
	say("   under the ground %.0f s of %.0f" % [to - from_, Snd.it.now - from])
	want(Snd.log.any(func(e): return e[1] == "drip" and e[2] == "echo"), "a great hall answers the drops")
	want(to < INF and to - from_ > 60.0, "he was under the ground and came out")
	want(open.is_empty(), "nothing of the open is heard in there: %s" % [open.keys()])
	await heard(["drip", "step_rock", "drop"], [], [], "cave")

## The small beasts of the cave, one after another, and his feet in a puddle.
func _critters() -> void:
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	await secs(2.0)
	Play.S.torch_on = true
	Play.wear()
	for b: Foe in Beasts.list: b.held = true
	var s: CaveSmall = Cave.it.small
	var stand := func(x: float, z: float, yaw: float) -> void:
		h().p = Vector3(Cave.AT.x + x, Cave.height(Cave.AT.x + x, Cave.AT.z + z), Cave.AT.z + z)
		h().v = Vector3.ZERO
		h().yaw = yaw
		main.view.yaw = yaw
	s._rat_next = 999.0
	await begin()
	var f: CaveSmall.Frog = s._frogs[0]
	stand.call(f.home.x + 0.6, f.home.z + 0.6, 0.0)
	await secs(1.5)
	stand.call(69.0, 77.0, 0.0)
	await step(2)
	s._rat_next = 0.0
	await secs(2.0)
	for r: Variant in s._rats: r.noses = minf(r.noses, 0.0)      # some nose about for long before they run
	await secs(4.0)
	stand.call(s._asleep[0][0] - 4.2, s._asleep[0][2] - 0.6, PI / 2.0)
	await secs(1.0)      # the eye comes after
	stand.call(s._asleep[0][0] - 2.2, s._asleep[0][2] - 0.3, PI / 2.0)
	await secs(6.0)
	var q: Array = s.plain.puddles.reduce(func(a, b): return a if a[3] > b[3] else b)      # the widest of them
	for i in 3:
		stand.call(q[0] - q[3] * 0.6, q[2], PI / 2.0)
		key(KEY_W)
		await secs(0.5)
		key(KEY_W, false)
		await secs(0.2)
	await heard(["frog", "rat_run", "bats_burst", "step_water"], ["splash"], [], "cave")
	Cave.leave(true)      # what comes after is out of doors
	await secs(1.0)

func _storm() -> void:
	await _hour(13.0)
	await tp(-30.0, 10.0)
	Sky3.set_kind("storm")
	await secs(3.0)
	await begin()
	await secs(60.0)
	await heard(["gust", "thunder"], ["cuckoo", "cricket"], ["rainH", "wind", "leaves"])

func _rite() -> void:
	await begin()
	await _blot()      # (in the village the bowls burn already and the lightning writes the stone: torch_on and rune_fill are heard at his own altar only)
	await heard(["talk", "drum", "lur", "drip|blood_run", "stone_rise", "rite_rise", "bolt", "stone_shatter", "crowd_breath", "rite_voice"], [], [])

## The rite's music as the game holds it: it grows with k, one after another; it is gone at once at the stillness, with the wind and the birds; no song comes into it; left alone it goes by itself.
func _layers() -> void:
	await _hour(13.0)
	await tp(60.0, 4.0)
	await begin()
	var came := {}
	for i in 60:
		Snd.rite(i / 59.0, 2.0)
		await secs(0.5)
		for n: String in Snd.RISE:
			if not came.has(n) and Snd.it.stacks.rite.parts[n].v > 0.1: came[n] = snappedf(i / 59.0, 0.01)
	say("   the layers came in at %s" % came)
	for n: String in Snd.RISE:
		if not came.has(n): say("!! layers: never came: " + n)
		elif came[n] < Snd.RISE[n][0]: say("!! layers: too soon: " + n)
	if Snd.it.on_now.get("rite_wind", 0.0) < 0.05: say("!! layers: no wind")
	Snd.rite(-1.0)
	Snd.quiet(0.0, 0.4)
	await secs(1.0)
	if Snd.it.layered("rite"): say("!! layers: still there in the stillness")
	if Snd.it.left_of > 0.01: say("!! layers: the world is not still")
	Snd.quiet(1.0, 2.0)
	await secs(3.0)
	if Snd.it.left_of < 0.99: say("!! layers: the world did not come back")
	Snd.rite(0.5)
	await secs(130.0)
	if Snd.it.layered("rite"): say("!! layers: a rite left alone goes on")
	await heard([])
	Snd.region = "south"
	Ears.spot("market", h().p, 18.0)
	Ears.spot("harbour", h().p + Vector3(30, 0, 0), 20.0)
	await begin()
	await secs(60.0)
	say("   in a market: %s" % str(Snd.it.on_now.keys()))
	Ears.forget()
	Snd.region = "home"
	await heard([])

## Every place of chapter 2, one after another: it must have its bed, and the bell must ring the hour; then every name that is written down for the builders.
func _places() -> void:
	await _hour(13.0)
	await tp(60.0, 4.0)
	await begin()
	for what: String in Ears.SPOTS:
		for t: float in [13.0, 0.5]:
			await _hour(t)
			Ears.spot(what, h().p, 20.0)
			await secs(3.0)
			var S: Dictionary = Ears.SPOTS[what]
			var bed: String = S.day if t > 6.0 else S.night
			if bed != "" and Snd.it.on_now.get(bed, 0.0) < 0.02: say("!! places: %s at %.0f: no %s (%s)" % [what, t, bed, str(Snd.it.on_now.get(bed, 0.0))])
			Ears.forget()
			await secs(1.0)
	Data.home().spots = [["inn", h().p.x, h().p.y, h().p.z, 20.0]]      # what a water names itself is laid without being asked
	Ears.forget()
	await secs(1.5)
	if Ears.spots.size() != 1: say("!! places: a water's own places are not laid")
	Data.home().erase("spots")
	Ears.forget()
	await _hour(11.97)
	Snd.log.clear()
	Ears.spot("church", h().p + Vector3(60, 0, 0), 12.0)
	await secs(3.0)
	await _hour(12.02)
	await secs(22.0)
	var rung := Snd.log.filter(func(e): return e[1] == "church_bell").size()
	say("   the bell rang %d times at noon" % rung)
	if rung != 5: say("!! places: the bell should ring five times")
	Ears.forget()
	var names: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://sounds/names.json"))
	var none := []
	for n: String in names:
		if not n.contains(":") and Snd.it._entry("sounds", n).is_empty(): none.append(n)
	if not none.is_empty(): say("!! places: written down and not there: %s" % str(none))
	for n: String in Snd.ALSO:
		if Snd.it._entry("sounds", n).is_empty(): say("!! places: %s stands for nothing" % n)
	var deaf := []
	for n: String in Snd.it.index.new.sounds:
		var e: Dictionary = Snd.it.index.new.sounds[n]
		if e.has("far") and not n.contains("@") and Snd.it._reach(n) < e.far * 0.64: deaf.append(n)
	if not deaf.is_empty(): say("!! places: these do not carry as far as they say: %s" % str(deaf))
	for p: String in Snd.ELSEWHERE:
		if not Snd.it.index.new.music.has(p): say("!! places: no music for " + p)
	await heard([])

func _wolves() -> void:
	await begin()
	await _pack()
	await heard(["howl", "wolf", "tell|tell_wolf"], ["blackbird"], [], "night")

## A boar runs at him, and there is a tree between them.
func _trunk() -> void:
	await _hour(12.0)
	var home: Array = Beasts.HOMES.boar[0]
	await tp(home[0], home[1])
	var g = near(func(q): return q.k == "tree")[0]
	await begin()      # before it is there: it warns him within the first second
	var b = Beasts.make("boar", g.x + 7.0, g.z, {"once": true, "den": [[g.x + 7.0, g.z]]})
	b.grudge = 60.0
	var t := 0.0
	while t < 40.0 and not Snd.log.any(func(e): return e[1] == "trunkhit"):
		var u := Vector2(g.x - b.p.x, g.z - b.p.z).normalized()
		if b.st != "charge": h().p = Vector3(g.x + u.x * 1.5, Land.height(g.x + u.x * 1.5, g.z + u.y * 1.5), g.z + u.y * 1.5)
		Play.S.hp = 100.0
		await step()
		t += F
	say("   after %.0f s" % t)
	await secs(1.0)
	Beasts.gone(b)
	await heard(["trunkhit", "tell|tell_boar"], ["fall"], [], "day")

## Among the village's beasts for two minutes by day, then a run at one of them, then an hour of the night.
func _farm() -> void:
	await _hour(11.0)
	var tame := Beasts.list.filter(func(q): return q.K.has("tame") and q.alive and Village.places[0].box[0] < q.p.x and q.p.x < Village.places[0].box[2] and q.p.z < Village.places[0].box[3] and q.p.z > Village.places[0].box[1])
	say("   %s" % [tame.map(func(q): return "%s %.0f,%.0f" % [q.k, q.p.x, q.p.z])])
	if not want(tame.size() > 0, "beasts in the village"): return
	await tp(tame[0].p.x + 4.0, tame[0].p.z)
	await begin()
	await secs(80.0)
	var kinds := {}
	for q in tame: if not kinds.has(q.k): kinds[q.k] = q
	if kinds.has("hen"): await tp(kinds.hen.p.x + 4.0, kinds.hen.p.z)
	await secs(80.0)
	var calm := Snd.log.filter(func(e): return e[1] in ["cow", "sheep", "goat", "hen"])
	want(calm.size() >= 2 and calm.size() < 14, "%d calls in two minutes and a half" % calm.size())
	for q in kinds.values():      # at one of each kind, running
		await tp(q.p.x + 4.0, q.p.z, q.p.x, q.p.z)
		key(KEY_W)
		key(KEY_SHIFT)
		await until(func(): return q.st == "flee", 2.0)
		key(KEY_W, false)
		key(KEY_SHIFT, false)
		q.hurt(5.0, h().p, 1.0)      # and struck: it has cried already
	await heard(["cow|sheep", "goat|hen"] + kinds.keys().map(func(k): return k + "_start"), [], [], "village")
	await _hour(23.5)
	Snd.log.clear()
	await secs(60.0)
	want(not Snd.log.any(func(e): return e[1].get_slice("_", 0) in ["cow", "sheep", "goat", "hen"]), "they are still at night")

## The wood of the scene `wood`, in winter with the snow lying.
func _snow() -> void:
	await _hour(9.0)
	Play.S.season = "winter"
	Sky3.set_season("winter", true)
	await tp(-40.0, -10.0)
	await begin()
	for a in [0.0, 1.6, 3.2, 4.7]:
		main.view.yaw = a
		key(KEY_W)
		await secs(9.0)
		key(KEY_W, false)
		await secs(3.0)
	say("   snow %.2f" % Snd.it.env.snow)
	await heard(["step_snow"], ["cuckoo", "cricket", "warbler", "blackbird", "finch", "step_grass"], ["wind"], "day")

## On the winter's ice: a hole, thin ice, through it (play1's own), then two minutes of standing still.
func _frozen() -> void:
	await begin()
	await _ice()
	await secs(120.0)
	await heard(["icecut", "icecreak", "icecrack", "icebreak", "icesing", "step_snow"], ["crack", "lap", "cricket"])

## The longest shadow, from the rowing boat.
func _shadow() -> void:
	await _hour(11.0)
	if Boat.at() == null: Boat.ready()
	var b = Boat.at()
	await tp(b.x + 1.0, b.z + 1.0)
	Boat.board()
	await secs(1.0)
	b.x = 420.0
	b.z = -330.0
	await secs(2.0)
	await begin()
	want(Deep.send("serpent"), "it comes")
	for i in 90:
		if not Deep.out(): break
		await secs(1.0)
	await heard(["passes"], ["thunder"], ["hull_small"], "deep")

func _start() -> void:
	await _hour(12.0)
	await tp(-3.0, 36.0)
	UI.open("title")
	await secs(2.0)
	await begin()
	await secs(5.0)
	want(Snd.it.where() == "title", "the start screen has its song: " + Snd.it.where())
	UI.shut(true)
	await secs(2.0)
	want(Snd.it.where() == "day", "and then the day's: " + Snd.it.where())
	await heard([], [], ["wind"], "title")
