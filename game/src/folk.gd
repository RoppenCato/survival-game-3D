class_name Folk
extends Node3D
## The people of the villages and how their days go (Robin, 2026-11-10 and 2026-11-15: they have patterns of things to do, not crowded, spread out, some together).
## Names and callings are the game's own world's; what they say is the lore's (src/ch1.gd). Up at dawn and by their own hearth; by day each goes from one piece
## of work to the next, and two now and then stop to talk; a meal at noon; of an evening they sit round the fire; then home, and to bed. When it rains they go in.
## How they move is Man.worker's (src/man.gd), how they find their way Net's (src/net.gd).

## who lives where: name, calling, woman. The names are the canon's for home water; who the three of Torstensdal are is Lorne, LD's (line.folk.own): Vigdis on her grandfather Torstein's land, Mundi, and Nanna who came over from Dagnysnes
const WHO := {
	0: [["Hallveig", "godi", true], ["Old Aslak", "elder", false, {"home": AslaksYard.NAME}], ["Gorm", "farmer", false], ["Eyvind", "weaver", false], ["Gunnhild", "farmer", true], ["Arnfinn", "smith", false],
		["Dagny", "weaver", true], ["Ketil", "fisher", false], ["Bera", "weaver", true]],
	1: [["Frida", "fisher", true], ["Halla", "merchant", true], ["Thorir", "merchant", false], ["Liv", "merchant", true], ["Ingolf", "farmer", false], ["Sigrun", "weaver", true]],
	2: [["Vigdis", "farmer", true], ["Mundi", "fisher", false], ["Nanna", "weaver", true]],
	3: [["Jorunn", "salt", true], ["Asa", "weaver", true], ["Hakon", "fisher", false], ["Eadric", "trader", false]],
	5: [["Gamli", "fisherman", false]]}

## what they wear: linen and wool, dyed as folk dyed (madder, woad, weld, walnut) or left as it grew
const DYE := ["9a5a3c", "5f7f98", "b7a04e", "7d8a58", "a08a6a", "8a6a50", "c9bda2", "6d7a86"]
const LEG := ["8a7a62", "6b665c", "9c8c6e"]
const TRIM := ["ffffff", "e0c070", "d0705a", "90b0c8"]
const SET := {
	"Hallveig": {"head": "head_f3", "body": "robe", "dye": "8c3a3a", "cloak": "4c4a50"},
	"Old Aslak": {"head": "head_m3", "body": "tunicB", "dye": "9c8e78", "cloak": "5a4a3c", "tall": 0.97},
	"Jorunn": {"head": "head_f2", "body": "dress", "dye": "5f7f98", "apron": true},
	"Gamli": {"head": "head_m4", "body": "tunicA", "dye": "a8874e", "apron": true, "tall": 0.96},
	"Eadric": {"head": "head_m1", "body": "tunicB", "dye": "3f6a6a", "cloak": "7a3a34"},
	"Arnfinn": {"head": "head_m2", "body": "tunicA", "apron": true},
	"Gorm": {"head": "head_m2"}}

## each villager's own face (Murray, AD: tools/sculpt/people_faces.py, made after the portraits)
const FACE := {
	"Gorm": "head_gorm", "Eyvind": "head_eyvind", "Arnfinn": "head_arnfinn", "Ketil": "head_ketil", "Thorir": "head_thorir",
	"Ingolf": "head_ingolf", "Mundi": "head_mundi", "Hakon": "head_hakon", "Eadric": "head_eadric", "Dagny": "head_dagny",
	"Bera": "head_bera", "Halla": "head_halla", "Liv": "head_liv", "Sigrun": "head_sigrun", "Vigdis": "head_vigdis",
	"Gunnhild": "head_gunnhild", "Frida": "head_frida", "Nanna": "head_nanna", "Jorunn": "head_jorunn", "Asa": "head_asa"}

## where there is something to do: at what, whose craft (any's if none), the work (Ways.DO) or the movement, what he holds
const AT_THE_LOOM := 0.60
const WORK := {"loom": ["weaver", "weave"], "quern": ["farmer", "grind"], "workbench": ["smith", "knock", "mallet"], "furnace": ["smith", "knock", "mallet"], "woodenWell": ["", "haul"],
	"dryingRack": ["fisher", "hang"], "stall": ["merchant", ""], "trough": ["farmer", "fork"], "haystack": ["farmer", "fork"], "choppingBlock": ["farmer", "split", "stoneAxe"],
	"practice": ["guard", "duel", "woodSword"]}      # a man of straw the jarl's guard strikes at
const LIKE := {"fisherman": "fisher", "salt": "merchant", "trader": "merchant"}      ## who does whose work, when there is none of his own

const AWAKE := 190.0              ## metres from him at which a village comes to life
const SEEN := 150.0

class Spot:                       ## a place to be at
	var x := 0.0
	var z := 0.0
	var yaw := 0.0
	var role := ""                ## whose work it is
	var own := false              ## and nobody else's
	var work := ""
	var clip := ""                ## a movement: "eat", "bless", "tend"
	var tool := ""
	var sit := false
	var bed: Variant = null       ## {x, y, z, a}
	var home: Variant = null      ## the house it is in

class Soul:
	var n := ""
	var role := ""
	var woman := false
	var more := {}                ## what else his water says of him (of_place)
	var i := 0
	var v: Place
	var fig: Fig
	var x := 0.0
	var y := 0.0
	var z := 0.0
	var yaw := 0.0
	var st := "stay"              ## "walk", "stay"
	var sits := false
	var fore := 0.0              ## how far before his place he stands
	var eats := false             ## he stands by the fire with his bowl
	var bowl := false             ## and has it in his hands
	var talk: Variant = 0         ## he speaks with the hero
	var d := 1e9                  ## how far the hero is
	var spot: Spot = null
	var post: Spot = null         ## somebody has told him to stand there
	var at: Spot = null           ## where he is by day more often than not
	var home: Variant = null      ## the lot he lives in
	var bed: Spot = null
	var path := PackedVector2Array()
	var pi := 0
	var t := 0.0                  ## how long he still stays
	var mate: Soul = null         ## whom he talks with
	var load := ""                ## in his arms as he goes
	var tool := ""
	var pace := 1.3
	var speed := 0.0
	var held := 0.0               ## how long he has waited for the hero to pass
	var eye := 0.0                ## while over 0 he looks at the hero
	var greeted := false
	var nod := 0.0
	var due := 0.0                ## seconds since his figure was posed last,
	var every := 0.0              ## and how many there are between two poses, so far off as he is (Glide)
	var turn := 1.0               ## his own share of that: they do not all come in the same picture
	var out := false              ## he was not in the picture when it was drawn last
	var lay := false
	var full := false
	var stale := false
	var solid := [0.0, -9999.0, 0.32, 0.0, -9.0, "folk", 0]
	var level := 0.0

class Place:
	var p: Dictionary             ## the village
	var i := 0
	var net: Net
	var who: Array[Soul] = []
	var spots: Array[Spot] = []
	var fire: Array[Spot] = []    ## round the fire outdoors
	var market: Array[Spot] = []  ## before the stalls and round the well, where whoever has nothing better to do is by day (the place's own "market": [[x, z, yaw], ...])
	var home: Array[Spot] = []    ## by the hearths
	var eve: Array[Spot] = []     ## in a town: by the doors and stalls a street's lantern shines on, where they stand and talk before they go home
	var on := false
	var t := 3.0
	var task := -1
	var laid := false             ## the net is there and the spots are chosen

static var it: Folk
static var list: Array[Soul] = []
static var _places: Array[Place] = []
static var _throng := 0      ## how many stood within 18 m of him in the last frame, and how many are counted in this one
static var _near := 0
static var _was := ""
static var _turned := false       ## one a frame finds his way, no more
static var _clock := 0.0

# ---------------------------------------------------------------- who they are

static func start() -> void:
	it = Folk.new()
	Main.it.add_child(it)
	list = []
	_places = []
	_was = ""
	_feast_till = -1.0
	Watch.forget()
	_rooms = {}
	_beds = {}
	for r: Dictionary in Houses.rooms: if r.get("lot"): _rooms.get_or_add(Vector2(r.lot.x, r.lot.z), []).append(r)
	for b: Dictionary in Village.beds: _beds.get_or_add(Vector2i(floori(b.x / 16.0), floori(b.z / 16.0)), []).append(b)
	for p: Dictionary in Village.places:
		var L := of_place(int(p.i))
		if L.is_empty(): continue
		var v := Place.new()
		v.p = p
		v.i = int(p.i)
		_places.append(v)
		for i in L.size(): if not _apart(L[i]): _born(v, v.who.size(), L[i])
		_houses(v)
		_alone(p, L)
	Pets.start(_places)

## Those of a place who live under its mountain, or alone somewhere (`apart`), are places of their own: no net of ways lies there, so each keeps to where he is (`at`), or goes to and fro between the places of his `beat`.
static func _apart(who: Array) -> bool:
	if who.size() < 4: return false
	return who[3].get("apart", false) or _stead(who)[0] > Land.UNDER

static func _stead(who: Array) -> Array: return who[3].get("at", who[3].get("beat", [[0.0, 0.0]])[0])

static func _alone(p: Dictionary, L: Array) -> void:
	var made: Array[Place] = []
	for who: Array in L:
		if not _apart(who): continue
		var at := _stead(who)
		var v: Place = null
		for o in made: if Vector2(o.p.focus[0] - at[0], o.p.focus[1] - at[1]).length() < 60.0: v = o
		if v == null:
			v = Place.new()
			v.i = 50 + 10 * int(p.i) + made.size()
			v.laid = true
			v.p = {"name": p.name, "i": v.i, "focus": [at[0], at[1]]}
			made.append(v)
		_born(v, v.who.size(), who)
		v.who[-1].stale = true
		if who[3].has("at"): v.who[-1].post = v.who[-1].at
	_places.append_array(made)

## Those who live at a place of the water that stands, as WHO has home water's; a fourth thing in a row (data/<water>/water.json) may say more of one: {home: the name of a lot, look: as SET has it, face,
## post: [x, z, yaw] where he stands day and night (a guard at a gate), at: [x, z, yaw] where he is by day most of the time (a merchant by his stall), beat: [[x, z, yaw], ...] a stretch of wall he walks to and fro on,
## at the height y; sits, does: that he sits there, what he works at; apart: he lives there alone, far from the rest; troll: one of the tussar (Trolls.person); pace; holds: what he has with him, by its place on him}.
static func of_place(i: int) -> Array: return WHO.get(i, []) if Waters.at_home() else Waters.people(i)

static func _born(v: Place, i: int, who: Array) -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = v.i * 131 + i * 17 + 5
	var q := Soul.new()
	q.n = who[0]
	q.role = who[1] if who[1] else ""
	q.woman = who[2]
	q.i = i
	q.v = v
	q.turn = 0.92 + 0.16 * fposmod(list.size() * 0.618, 1.0)
	q.due = 0.05 * fposmod(list.size() * 0.618, 1.0)
	if who.size() > 3: q.more = who[3]
	q.fig = Trolls.person(q.more.troll) if q.more.has("troll") else Fig.person(_looks(q, rnd))      # one of the tussar: ["Mosa", "tussar", true, {"troll": "mosa"}]
	q.fig.visible = false
	it.add_child(q.fig)
	q.x = v.p.focus[0]
	q.z = v.p.focus[1]
	q.pace = 1.05 if q.role == "elder" else 1.28 + rnd.randf() * 0.26
	if q.more.has("pace"): q.pace = q.more.pace
	for k: String in q.more.get("holds", {}): q.fig.hold(k, q.more.holds[k])
	if q.more.has("post"): q.post = _here(q.more.post[0], q.more.post[1], q.more.post[2])
	if q.more.has("at"):
		q.at = _here(q.more.at[0], q.more.at[1], q.more.at[2])
		q.at.sit = q.more.get("sits", false)
		q.at.work = q.more.get("does", "")
	q.solid[6] = list.size()
	Things.movers.append(q.solid)
	v.who.append(q)
	list.append(q)

static func _looks(q: Soul, rnd: RandomNumberGenerator) -> Dictionary:
	var pick := func(L: Array) -> String: return L[rnd.randi() % L.size()]
	var s: Dictionary = q.more.get("look", SET.get(q.n, {}))
	var head: String = s.head if s.has("head") else pick.call(["head_f1", "head_f1", "head_f2"] if q.woman else ["head_m1", "head_m2", "head_m1"])
	if FACE.has(q.n) and Waters.at_home(): head = FACE[q.n]      # after the draw, so that everybody keeps the clothes the portraits show
	var body: String = s.body if s.has("body") else "dress" if q.woman else pick.call(["tunicA", "tunicA", "tunicB"])
	var long := body == "dress" or body == "robe"
	var apron: bool = s.get("apron", false) or q.role in ["smith", "fisher", "weaver"] and rnd.randf() < 0.7
	var wear := [head, body, body + "_trim", body + "_shift", "boots", "armsF" if q.woman else "arms"]
	if head != "head_m4": wear.append(head + "_hair")
	if not long: wear.append("trousers")
	if apron: wear.append_array(["apronF", "apronF_trim"] if long else ["apron", "apron_trim"])
	if s.has("cloak"): wear.append_array(["cloak", "cloak_trim"])
	var tint := {body: Color(s.dye if s.has("dye") else pick.call(DYE)), body + "_trim": Color(pick.call(TRIM))}
	if not long: tint.trousers = Color(pick.call(LEG))
	if apron: tint["apronF" if long else "apron"] = Color("e4dccb") if long else Color("b08a5c")
	if s.has("cloak"): tint.cloak = Color(s.cloak)
	if float(Waters.it.get("snow", 0.0)) > 0.5: _warm(q, wear, tint, body, head)
	elif q.role in ["guard", "gateman"] and (q.more.has("post") or q.more.has("beat")): _on_watch(q, wear, tint, head)
	return {"wear": wear, "tint": tint, "helm": wear.has("ironCap"), "tall": s.tall if s.has("tall") else (0.94 if q.woman else 1.0) * (0.97 + rnd.randf() * 0.05)}

## Those who stand watch or walk the wall have an iron cap or a hood on, by turns; the jarl's men off duty go bare-headed (Murray, AD).
static func _on_watch(q: Soul, wear: Array, tint: Dictionary, head: String) -> void:
	if q.role == "guard" and q.i % 3:
		wear.append("ironCap")
		return
	wear.erase(head + "_hair")
	wear.append_array(Garb.UP.on)
	wear.erase("cloak_trim")      # its band came through the hood's cape
	tint.woolHoodUp = Garb.colour("soot" if q.role == "guard" else "walnut").darkened(0.12)      # never red over a red coat: with his white beard he was Father Christmas

## In the north they are dressed for it (the choice of who wears what is mine): coats of reindeer or a cloak of heavy wool over home's own cut, hoods, bound legs, boots with the fur inside.
## Those who stand by a fire all day are bare-headed, and every third besides, so that there are faces and hair to see in a lane.
const FURS := ["reindeerCoat", "trollCoat"]
static func _warm(q: Soul, wear: Array, tint: Dictionary, body: String, head: String) -> void:
	var long := body == "dress" or body == "robe"
	var on := func(p: String, dye := "") -> void:
		for m: String in Garb.PIECE[p].on if Garb.PIECE.has(p) else Garb.UP.on if p == "woolHoodUp" else Garb.PLAIN[p]: wear.append(m)
		if dye: tint[p] = Garb.colour(dye)
	wear.erase("boots")
	on.call("furBoots")
	if not long:
		wear.erase("trousers")
		tint.erase("trousers")
		on.call("boundLegs", ["walnut", "soot", "slate"][q.i % 3])
	var coat: bool = not long and q.i % 3 != 1 and not wear.has("apron")
	if coat:
		for m: String in [body, body + "_trim", body + "_shift"]: wear.erase(m)
		tint.erase(body)
		tint.erase(body + "_trim")
		on.call(FURS[int(q.i % 5 == 0)])
	elif not wear.has("cloak"): on.call("cloak")
	if not coat: tint.cloak = Garb.colour(["woad", "madder", "walnut", "moss", "slate"][q.i % 5]).darkened(0.18)
	if q.role in ["smith", "cook"] or q.i % 3 == 2 or q.role == "elder": return
	wear.erase(head + "_hair")
	if coat and q.i % 2 == 0: on.call("reindeerHood")
	else: on.call("woolHoodUp", ["madder", "weld", "woad", "chalk"][(q.i / 2) % 4])

## Each has a house of his own, the one of his craft if there is one, and a bed in it.
static func _houses(v: Place) -> void:
	var many := {}               # how many beds each house has, by where it stands: counted once, a city has hundreds of both
	var lots := _lots(v.p)
	for o: Dictionary in lots: many[Vector2(o.x, o.z)] = _beds_in(o)
	lots = lots.filter(func(o): return many[Vector2(o.x, o.z)] > 0)
	if lots.is_empty(): lots = _lots(v.p).filter(func(o): return o.id in ["longhouse", "house"])
	if lots.is_empty(): return
	var lives := {}
	for q in v.who:
		var best = null
		var m := 1e9
		var own := lots.filter(func(o): return q.more.has("home") and o.get("name") == q.more.home)
		for o in own if own else lots.filter(func(o): return not o.get("only")):      # a house may be kept for the one it is named for
			var n: float = lives.get(o.z * 1000.0 + o.x, 0) * 2.0 - (3.0 if o.what == LIKE.get(q.role, q.role) else 0.0)
			var room: int = many.get(Vector2(o.x, o.z), 0)
			if lives.get(o.z * 1000.0 + o.x, 0) >= room: n += 50.0
			if n < m:
				m = n
				best = o
		q.home = best
		lives[best.z * 1000.0 + best.x] = lives.get(best.z * 1000.0 + best.x, 0) + 1

static var _rooms := {}           ## the rooms of each house, by where it stands
static var _beds := {}            ## the beds by squares of 16 m

static func _beds_in(o: Dictionary) -> int:
	var box := Houses.box({"x0": o.x - o.w / 2.0, "x1": o.x + o.w / 2.0, "z0": o.z - o.d / 2.0, "z1": o.z + o.d / 2.0, "a": o.get("a", 0.0)})
	for r: Dictionary in _rooms.get(Vector2(o.x, o.z), []): box = box.merge(Houses.box(r))
	var n := 0
	for i in range(floori(box.position.x / 16.0), floori(box.end.x / 16.0) + 1):
		for j in range(floori(box.position.y / 16.0), floori(box.end.y / 16.0) + 1):
			for b: Dictionary in _beds.get(Vector2i(i, j), []): n += int(_in(o, b))
	return n

## Whether something is in a house (its lot).
static func _in(o: Dictionary, b: Dictionary) -> bool:
	var q := Vector2(b.x - o.x, b.z - o.z).rotated(o.get("a", 0.0))
	if absf(q.x) < o.w / 2.0 and absf(q.y) < o.d / 2.0: return true
	return _rooms.get(Vector2(o.x, o.z), []).any(func(r: Dictionary) -> bool:      # a chamber of it behind its plot: the house half in the rock
		var p := Houses.into(r, b.x, b.z)
		return p.x > r.x0 and p.x < r.x1 and p.y > r.z0 and p.y < r.z1)

## Whether something belongs to a village: it says so itself (p, in the waters made by tools/world/water.py), or it is near its middle.
static func _is_of(p: Dictionary, o: Dictionary, r := 75.0) -> bool:
	if o.has("p"): return int(o.p) == int(p.i)
	return int(o.get("l", p.l)) == int(p.l) and Vector2(o.x - p.focus[0], o.z - p.focus[1]).length() < r

static func _lots(p: Dictionary) -> Array:
	var o := []
	for r: Dictionary in Houses.rooms:
		if r.get("lot") and int(r.l) == int(p.l) and _is_of(p, r.lot): o.append(r.lot)
	return o

# ---------------------------------------------------------------- the village laid out for them, when he first comes near it

static func _wake(v: Place) -> void:
	var p := v.p
	TheirGround.learn(p)
	var box := Rect2(p.focus[0], p.focus[1], 0, 0)
	for o in _lots(p): box = box.merge(Houses.box({"x0": o.x - o.w / 2.0, "x1": o.x + o.w / 2.0, "z0": o.z - o.d / 2.0, "z1": o.z + o.d / 2.0, "a": o.get("a", 0.0)}))
	if p.get("pier"): box = box.expand(Vector2(p.pier.x, p.pier.z))
	if p.get("altar"): box = box.expand(Vector2(p.altar.x, p.altar.z))
	for q: Array in p.get("reach", []): box = box.expand(Vector2(q[0], q[1]))      # where its ways go that lie beyond its houses: the ramp and the stair between a castle's two yards
	box = box.grow(9.0)
	var on := what_stands(box)
	var l := Land.land_at(p.focus[0], p.focus[1])
	v.task = WorkerThreadPool.add_task(func() -> void: v.net = Net.new(l, box, on[0], on[1], on[2], on[3], Vector2(p.focus[0], p.focus[1])), false, "the ground of " + p.name)

## What a net is laid out from: the walls, what stands on the ground, the floors and the doors there (Net._init).
static func what_stands(box: Rect2) -> Array:
	var walls := Things.walls_in(box.grow(2.2))      # a town's wall is as thick as that, and reaches in from outside their ground
	var solids := Things.solids.filter(func(q): return box.grow(q[2] + 0.3).has_point(Vector2(q[0], q[1])) and (q.size() < 6 or q[5] != "folk") and (q[4] < -50.0 or _on_the_ground(q)))
	var slabs: Array = Data.home().slabs.filter(func(s): return box.intersects(Houses.box(s)))
	var doors := []
	for d in Village.doors:
		if box.has_point(Vector2(d.x, d.z)): doors.append(Vector3(d.x, d.z, d.a))
	return [walls, solids, slabs, doors]

## Whatever stands on the ground, or on a floor low over it, also what was set there at a height of its own.
static func _on_the_ground(q: Array) -> bool:
	if q[4] < -50.0: return true
	var g := Land.height(q[0], q[1])
	return q[4] < g + 0.4 or q[4] < g + 1.8 and q[4] < Things.slab_at(q[0], q[1], q[4] + 0.3) + 0.4

static func _woken(v: Place) -> void:
	_spots(v)
	for q in v.who: _stand_at(q, _pick(q))

func _exit_tree() -> void:
	for v in _places:
		if v.task >= 0: WorkerThreadPool.wait_for_task_completion(v.task)
		v.task = -1
		for q in v.who:          # they hold on to one another: let go, or every load leaves a village behind in the memory
			q.v = null
			q.mate = null
		v.who = []

static func _spot(v: Place, x: float, z: float, fx: float, fz: float, role := "") -> Spot:
	var k := v.net.near(x, z, 1.6)
	if k < 0: return null
	var at := v.net.place(k)
	var s := Spot.new()
	s.x = at.x
	s.z = at.y
	s.yaw = atan2(fx - at.x, fz - at.y)
	s.role = role
	v.spots.append(s)
	return s

## A wall between the thing and him who would work at it.
static func _walled(a: Vector2, b: Vector2) -> bool:
	return Things.walls_near(b.x, b.y).any(func(w: Array) -> bool: return Geometry2D.segment_intersects_segment(a, b, Vector2(w[0], w[1]), Vector2(w[2], w[3])) != null or Geometry2D.get_closest_point_to_segment(b, Vector2(w[0], w[1]), Vector2(w[2], w[3])).distance_to(b) < w[4] + 0.1)

static func _spots(v: Place) -> void:
	var p := v.p
	var f := Vector2(p.focus[0], p.focus[1])
	for q: Dictionary in Data.home().v_things:
		if not WORK.has(q.n) or not _is_of(p, q): continue
		var d: float = q.r + 0.55
		for a: float in [q.a] if q.n == "stall" else [q.a, q.a + 1.57, q.a - 1.57, q.a + 3.14]:
			if not v.net.is_free(q.x + sin(a) * d, q.z + cos(a) * d) or _walled(Vector2(q.x, q.z), Vector2(q.x + sin(a) * d, q.z + cos(a) * d)): continue
			if a != q.a and not is_same(Houses.room_at(q.x + sin(a) * d, q.z + cos(a) * d), Houses.room_at(q.x, q.z)): continue      # not through the wall it stands against
			var s := _spot(v, q.x + sin(a) * d, q.z + cos(a) * d, q.x, q.z, WORK[q.n][0])
			if s:
				s.work = WORK[q.n][1]
				if WORK[q.n].size() > 2: s.tool = WORK[q.n][2]
				if q.n == "loom":      # the hands go to the cloth itself: not somewhere in the nearest free square
					s.x = q.x + sin(a) * AT_THE_LOOM
					s.z = q.z + cos(a) * AT_THE_LOOM
					s.yaw = a + PI
			break
	var looks := {}      # which way each door looks: a house's first need not be on its front (a smithy with its back to the yard: they stood inside its wall)
	for d in Village.doors: looks[Vector2(d.x, d.z)] = d.a
	for o: Dictionary in _lots(p):
		if o.get("door") and not o.get("ruin") and not o.get("only"):
			var way: float = looks.get(Vector2(o.door.x, o.door.z), o.get("a", 0.0))
			var side := Vector2(1.5, 1.7).rotated(-way)
			var on := Vector2(1.5, 6.0).rotated(-way)
			var s := _spot(v, o.door.x + side.x, o.door.z + side.y, o.door.x + on.x, o.door.z + on.y)
			if s and _lantern_near(s): v.eve.append(s)
	for q: Array in p.get("market", []):
		if v.net.is_free(q[0], q[1]): v.market.append(_here(q[0], q[1], q[2]))
	v.eve.append_array(v.market.filter(_lantern_near))
	if v.eve: for l: Dictionary in Village.lamps: if l.get("night"): _two_under(v, l)
	if p.get("pier"):
		var e: Dictionary = p.pier
		_spot(v, e.x - e.dx * 0.8, e.z - e.dz * 0.8, e.x + e.dx * 9.0, e.z + e.dz * 9.0, "fisher")
		var s := _spot(v, e.x - e.dx * 4.0, e.z - e.dz * 4.0, e.x - e.dx * 4.0 + e.dz, e.z - e.dz * 4.0 - e.dx, "fisher")
		if s: s.work = "mend"
	for q: Dictionary in Village.plots:
		if not _is_of(p, q): continue
		for a in [Vector2(2.1, 0), Vector2(0, 1.7)]:
			var s := _spot(v, q.x + a.x, q.z + a.y, q.x, q.z, "farmer")
			if s: s.work = "weed"
	if p.get("table"):
		var s := _spot(v, p.table.x + sin(p.table.a) * 1.1, p.table.z + cos(p.table.a) * 1.1, p.table.x, p.table.z, "farmer")
		if s: s.work = "cut"
	if p.get("altar"):
		var s := _spot(v, p.altar.x + 1.9, p.altar.z + 1.4, p.altar.x, p.altar.z, "godi")
		if s:
			s.own = true
			s.clip = "bless"
	# round the fire of an evening: on the logs first, then on the ground between them; and by the hearths
	var outdoors := Village.fires.filter(func(q): return q.high < 0.2 and _is_of(p, q, 70.0))
	outdoors.sort_custom(func(a, b): return Vector2(a.x, a.z).distance_to(f) < Vector2(b.x, b.z).distance_to(f))
	if outdoors: _on_logs(v, outdoors[0])
	for o: Dictionary in Village.fires:
		if o.high <= 0.2 or o.get("forge") or not _is_of(p, o): continue
		var there := 0
		for l: Dictionary in _lots(p):         # a house with benches of its own: they sit on those
			if not _in(l, o): continue
			var own := Village.seats.filter(func(q): return q.has("y") and _in(l, q))
			own.sort_custom(func(a, b): return Vector2(a.x - o.x, a.z - o.z).length() < Vector2(b.x - o.x, b.z - o.z).length())
			for q: Dictionary in own.slice(0, 6):
				var s := Spot.new()
				s.x = q.x
				s.z = q.z
				s.yaw = q.a
				s.sit = true
				s.home = l
				v.home.append(s)
				there += 1
		if there > 0: continue
		for s in _ring(v, o, 7, 1.35, o.x):
			var y := Things.slab_at(s.x, s.z, o.y + 0.2)
			if not is_finite(y): continue      # no floor there: beyond the wall of a narrow house
			there += 1
			if there > 4: break
			Things.put("stool", s.x - sin(s.yaw) * 0.12, s.z - cos(s.yaw) * 0.12, {"y": y, "ry": s.yaw})
			for l: Dictionary in _lots(p): if _in(l, {"x": s.x, "z": s.z}): s.home = l
			v.home.append(s)
	for q in v.who:
		if q.post or q.more.has("beat"): continue      # he stands there by night too: the bed is somebody else's
		for b: Dictionary in Village.beds:
			if q.home != null and _in(q.home, b): q.bed = _lie_in(v, b)
			if q.bed: break
		if q.bed == null: q.bed = _hide_down(v, q)
		if q.bed == null and q.home != null:      # his house cannot be walked into (its doors look at a bank, in a town on a hill): he moves to another
			for with_others: bool in [false, true]:      # to one that stands empty, else to somebody who has a bed to spare
				for o: Dictionary in _lots(p):
					if o.get("only") or not with_others and v.who.any(func(w): return w != q and _same(w.home, o)): continue
					for b: Dictionary in Village.beds:
						if _in(o, b): q.bed = _lie_in(v, b)
						if q.bed: break
					if q.bed:
						q.home = o
						break
				if q.bed: break

## Room for two to stand and talk under a street's lantern.
static func _two_under(v: Place, l: Dictionary) -> void:
	var k := v.net.near(l.x, l.z, 1.6)
	if k < 0: return
	var a := v.net.place(k)
	for i in 8:
		var b := a + Vector2(sin(i * PI / 4.0 + l.x), cos(i * PI / 4.0 + l.x)) * 1.3
		if not v.net.is_free(b.x, b.y) or not v.net.clear(a, b): continue
		var yaw := atan2(b.x - a.x, b.y - a.y)
		v.eve.append_array([_here(a.x, a.y, yaw), _here(b.x, b.y, yaw + PI)])
		return

## Whether a street's lantern shines on that place.
static func _lantern_near(s: Spot) -> bool:
	return Village.lamps.any(func(l: Dictionary) -> bool: return l.get("night") and absf(l.x - s.x) < 11.0 and absf(l.z - s.z) < 11.0)

## His place by a bed, if it is nobody's yet and he can come to it.
static func _lie_in(v: Place, b: Dictionary) -> Spot:
	if v.who.any(func(w): return w.bed != null and is_same(w.bed.bed, b)): return null
	var k := v.net.near(b.x + sin(b.a) * 1.0, b.z + cos(b.a) * 1.0, 2.0)
	if k < 0: return null
	var at := v.net.place(k)
	var s := Spot.new()
	s.x = at.x
	s.z = at.y
	s.yaw = b.a
	s.bed = b
	return s

## Where there are more people than beds, one sleeps on a hide by the hearth.
static func _hide_down(v: Place, q: Soul) -> Spot:
	for s in v.home:
		if q.home != null and not _same(s.home, q.home) or _anothers(q, s.home): continue
		for i in 48:
			var a := i / 16.0 * TAU
			var x := s.x - sin(s.yaw) * (0.8 + 0.5 * floorf(i / 16.0))
			var z := s.z - cos(s.yaw) * (0.8 + 0.5 * floorf(i / 16.0))
			var along := Vector2(sin(a), cos(a))
			var lies := func(n: int) -> bool:       # nothing stands there, and no stool either
				var p := Vector2(x, z) + along * n * 0.25
				return v.net.is_free(p.x, p.y) and not v.home.any(func(o): return Vector2(o.x, o.z).distance_to(p) < 0.6)
			if not range(-4, 5).all(lies): continue
			if v.who.any(func(w): return w.bed != null and Vector2(w.bed.x - x, w.bed.z - z).length() < 2.2): continue
			var y := Things.slab_at(x, z, Land.height(x, z) + 0.6)
			if Houses.room_at(x, z) == null: continue
			Things.put("iHide_2", x, z, {"y": y + 0.02, "ry": a})
			var o := Spot.new()
			o.x = x + along.x * 0.9
			o.z = z + along.y * 0.9
			o.yaw = a
			o.home = s.home
			o.bed = {"x": x, "z": z, "y": y - 0.42, "a": a}
			return o
	return null

## The logs that lie round the fire, and a few more where there are none; the side away from the wood is left open.
static func _on_logs(v: Place, f: Dictionary) -> void:
	for l: Dictionary in Village.seats:
		var to := Vector2(f.x - l.x, f.z - l.z)
		if to.length() > 3.4: continue
		for side: float in [-0.28, 0.28]:
			var s := Spot.new()
			s.yaw = atan2(to.x, to.y)
			s.x = l.x + cos(l.a) * side - sin(s.yaw) * 0.02
			s.z = l.z - sin(l.a) * side - cos(s.yaw) * 0.02
			s.sit = true
			if _beside(s.x, s.z): continue
			v.fire.append(s)
			if to.length() < 1.6: break
	var more := 0
	for s in _ring(v, f, 11, 2.35 if f.get("big") else 1.8, 0.3):
		if v.fire.any(func(o): return Vector2(o.x - s.x, o.z - s.z).length() < 1.15): continue
		more += 1
		if more > 5: break
		Things.put("logSeat", s.x, s.z, {"ry": s.yaw, "sink": 0.02})
		v.fire.append(s)

## Whether a stall or a wall is so near a seat that who sits there would be in it.
static func _beside(x: float, z: float) -> bool:
	var y := Land.height(x, z)
	for w in Things.walls_near(x, z):
		if w[5] > y + 0.6 and w[6] < y + 1.2 and Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(w[0], w[1]), Vector2(w[2], w[3])).distance_to(Vector2(x, z)) < w[4] + 0.25: return true
	return false

static func _ring(v: Place, f: Dictionary, n: int, r: float, turn: float) -> Array[Spot]:
	var o: Array[Spot] = []
	for i in n:
		var a := turn + float(i) / n * TAU
		var x: float = f.x + sin(a) * r
		var z: float = f.z + cos(a) * r
		if not v.net.is_free(x, z) or Things.near(x, z).any(func(q: Array) -> bool: return q.size() > 5 and q[5] == "stool" and Vector2(q[0] - x, q[1] - z).length() < 0.6): continue      # nor on top of one that stands there already
		var s := Spot.new()
		s.x = x
		s.z = z
		s.yaw = a + PI
		s.sit = true
		o.append(s)
	return o

# ---------------------------------------------------------------- their day

static var _feast := -1
static var _feast_till := -1.0

static func _phase(ahead := 0.0) -> String:
	var t: float = Play.S.day.t
	if t > 18.7 and t < 22.4: t = minf(t + ahead, 22.5)
	return "night" if t > 22.4 or t < 5.2 else "late" if t > 21.3 else "eve" if t > 18.7 else "dawn" if t < 6.8 else "noon" if t > 12.0 and t < 12.9 else "day"

## In hours: who lives far from the fire leaves it the sooner of an evening.
static func _way_home(q: Soul) -> float:
	return 0.0 if q.home == null else maxf(0.0, Vector2(q.home.x - q.x, q.home.z - q.z).length() - 45.0) * 1.8 / 1.25 / 50.0

static func _wet() -> bool: return Weather.sheltered()

## In a town the street is not empty the moment the stalls close: one goes home at seven, another stands by a lit door until nine. The hour he goes, each his own (19.2 to 21.2).
static func _goes_home(q: Soul) -> float: return 19.2 + 2.0 * fposmod(q.i * 0.618 + 0.35, 1.0)

static func _any(q: Soul, L: Array) -> Spot:
	var F := L.filter(func(s): return not q.v.who.any(func(w): return w != q and w.spot == s) and _room(q, s.x, s.z, null, 0.45))
	var wide := F.filter(func(s): return _room(q, s.x, s.z, null, 0.7))      # not close up to another while there is room elsewhere
	return wide.pick_random() if wide else F.pick_random() if F else null

static func _hearth(q: Soul) -> Spot:
	var s := _any(q, q.v.home.filter(func(o): return _same(o.home, q.home)))
	return s if s else _any(q, q.v.home.filter(func(o): return not _anothers(q, o.home)))

## Whether two are one house. By where they stand: a house of several rooms is written down once for each, and these are not the same thing to the machine (Old Aslak sat by another's hearth for it, a hundred metres off).
static func _same(a: Variant, b: Variant) -> bool: return a != null and b != null and a.x == b.x and a.z == b.z

## A house kept for one man alone: nobody else sits down in it.
static func _anothers(q: Soul, l: Variant) -> bool: return l != null and l.get("only") and not _same(l, q.home)

## The next thing for him to do: his own craft most of the time, else a turn about the place.
static func _pick(q: Soul) -> Spot:
	var v := q.v
	if q.post: return q.post
	if q.more.has("beat"): return _here(q.more.beat[0][0], q.more.beat[0][1], q.more.beat[0][2])
	if _feasts(q): return _or(_any(q, v.fire), _hearth(q))
	var h := _phase(_way_home(q))
	if q.n == AslaksYard.HIS and Waters.at_home():
		var s := AslaksYard.picks(h, _wet())
		if s: return s
	if h == "night": return q.bed if q.bed else _hearth(q)
	if h == "late" or h == "dawn": return _or(_hearth(q), _any(q, v.fire))
	if _wet() and q.role != "godi" and q.role != "elder" or h == "eve" and _wet(): return _or(_hearth(q), _any(q, v.fire))
	if h == "eve" and q.at and q.more.has("late"): return q.at      # who has guests of an evening
	if h == "eve" and v.eve and Play.S.day.t < _goes_home(q):
		if q.at and Play.S.day.t < 19.3 and randf() < 0.5: return q.at      # he packs his stall together
		var s := _out_late(q)
		if s: return s
	if h == "eve": return _or(_any(q, v.fire), _hearth(q))
	if h == "noon" and randf() < (0.75 if v.market.is_empty() else 0.25): return _or(_any(q, v.fire), _hearth(q))      # a town with a market eats there, standing
	if q.at and randf() < 0.85: return q.at
	if v.market and randf() < 0.55 and not q.role in ["merchant", "guard"]:
		var s := _any(q, v.market)
		if s: return s
	var own := v.spots.filter(func(s): return s.role == q.role)
	if own.is_empty(): own = v.spots.filter(func(s): return s.role != "" and s.role == LIKE.get(q.role, ""))
	var free := v.spots.filter(func(s): return s.role == "" and not s.own)
	if q.role == "elder": return _or(_any(q, v.fire) if randf() < 0.6 else null, _any(q, free))
	if q.role == "godi": return _or(_any(q, own) if randf() < 0.6 else null, _any(q, free))
	return _or(_or(_any(q, own) if randf() < 0.68 else null, _any(q, free)), _or(_any(q, own), _any(q, v.spots.filter(func(s): return not s.own))))

static func _or(a: Spot, b: Spot) -> Spot: return a if a else b

## Where one stands of an evening: rather in the streets he walks in just now, up to eleven of them, for a town's few are lost in all its lanes. They come there on foot.
static func _out_late(q: Soul) -> Spot:
	var by := q.v.eve.filter(func(s: Spot) -> bool: return absf(s.x - _eye.x) < 42.0 and absf(s.z - _eye.z) < 42.0)
	var s: Spot = null
	if randf() < 0.75 and q.v.who.filter(func(o: Soul) -> bool: return o != q and o.spot in by).size() < 11: s = _any(q, by)
	return s if s else _any(q, q.v.eve)

static func _stand_at(q: Soul, s: Spot) -> void:
	q.spot = s
	q.path = PackedVector2Array()
	q.st = "stay"
	q.t = 4.0 + randf() * 16.0
	q.load = ""
	if s:
		q.x = s.x
		q.z = s.z
		q.yaw = s.yaw
		_take(q, s.tool)
	elif q.v.net:
		var k := q.v.net.near(q.v.p.focus[0], q.v.p.focus[1], 6.0)
		if k >= 0:
			q.x = q.v.net.place(k).x
			q.z = q.v.net.place(k).y
	if q.more.has("y"): q.y = q.more.y      # up on the wall
	q.level = _floor(q)
	q.y = q.level

## To the other end of the stretch of wall he keeps, and a look out over the land there.
static func _round(q: Soul) -> void:
	var L: Array = q.more.beat.duplicate()
	if Vector2(q.x - L[0][0], q.z - L[0][1]).length() > Vector2(q.x - L[-1][0], q.z - L[-1][1]).length(): L.reverse()
	q.path = PackedVector2Array([Vector2(q.x, q.z)])
	for p: Array in L.slice(1): q.path.append(Vector2(p[0], p[1]))
	q.spot = _here(L[-1][0], L[-1][1], L[-1][2])
	q.t = 7.0 + randf() * 14.0
	q.pi = 1
	q.st = "walk"

static func _go(q: Soul, s: Spot) -> void:
	if q.more.has("beat"): return _round(q)
	var from := Vector2(q.x, q.z)
	var out := _before(q.v, q.spot) if q.st == "stay" and q.spot else from
	if out.distance_to(from) > 1.6: out = from      # he is not at it: talking, or set down elsewhere
	q.spot = s
	q.t = 18.0 + randf() * 32.0 if s and (s.work or s.sit) else 9.0 + randf() * 16.0
	if s == null: return
	if q.v.net == null: return _stand_at(q, s)
	q.path = q.v.net.path(out, _before(q.v, s))
	q.pi = 0 if out.distance_to(from) > 0.3 else 1
	if q.path.size():
		var last := q.path.size() - 1
		if s.sit and last > 0: q.path.append(Vector2(s.x, s.z))
		else: q.path[last] = Vector2(s.x, s.z)
	if q.path.size() == 1 and from.distance_to(Vector2(s.x, s.z)) > 0.3:      # a step or two to the bench beside him is walked as well
		q.path = PackedVector2Array([from, Vector2(s.x, s.z)])
		q.pi = 1
	q.st = "walk" if q.path.size() > 1 else "stay"
	_take(q, "")
	# every third time or so with something in his arms
	q.load = ["basket", "bucket", "firewood"].pick_random() if q.st == "walk" and q.post == null and not s.sit and s.bed == null and q.role in ["farmer", "fisher", "weaver", "salt", "fisherman"] and from.distance_to(Vector2(s.x, s.z)) > 9.0 and randf() < 0.42 else ""
	if q.path.is_empty():
		if q.d < 90.0 and s.bed == null:      # no way there: he does not leap to it before his eyes, but thinks of something else
			q.spot = _here(q.x, q.z, q.yaw)
			q.t = 1.0 + randf() * 3.0
		else: _stand_at(q, s)

## Where he stands before he sits down there, and when he has got up: the nearest free square to a bench against a wall may lie beyond the wall.
static func _before(v: Place, s: Spot) -> Vector2:
	if not s.sit or v.net == null: return Vector2(s.x, s.z)
	var k := v.net.near(s.x + sin(s.yaw) * 0.6, s.z + cos(s.yaw) * 0.6, 0.9)
	return v.net.place(k) if k >= 0 else Vector2(s.x, s.z)

static func _take(q: Soul, tool: String) -> void:
	if q.tool == tool: return
	q.tool = tool
	if not Rite.bears(q): q.fig.hold("R", tool if tool else null)

# ---------------------------------------------------------------- each frame

static var _eye := Vector3.ZERO
static var _ahead := Vector3.FORWARD

static func tick(dt: float, h: Hero) -> void:
	if it == null or dt <= 0.0: return
	Watch.tick()
	_eye = Main.it.cam.global_position
	_ahead = -Main.it.cam.global_basis.z
	_turned = false
	_throng = _near
	Man.cloaks = 10.5 if _throng > 8 else Man.CLOAK
	_near = 0
	_clock += dt
	var ph := _phase() + (" wet" if _wet() else "")
	var change := ph != _was and _was != ""
	_was = ph
	for v in _places:
		var far := Vector2(h.p.x - v.p.focus[0], h.p.z - v.p.focus[1]).length()
		if far > AWAKE:
			if v.on: _sleep(v)
			continue
		if not v.laid:
			if v.task < 0: _wake(v)
			elif WorkerThreadPool.is_task_completed(v.task):
				WorkerThreadPool.wait_for_task_completion(v.task)
				v.task = -1
				v.laid = true
				_woken(v)
			if not v.laid: continue
		if not v.on:
			v.on = true
			for q in v.who:
				if q.stale: _stand_at(q, _pick(q))
				q.stale = false
		v.t -= dt
		if v.t < 0.0:
			v.t = 14.0 + randf() * 14.0
			if ph == "day" or ph == "eve" and v.eve: _meet(v)
		for q in v.who:
			if change and q.post == null: q.t = randf() * 9.0      # who has been set at a post stays there (a torch went out of a hand for a frame in the rite, when the weather turned)
			_one(q, dt, h)

static func _sleep(v: Place) -> void:
	v.on = false
	for q in v.who:
		q.fig.visible = false
		q.d = 1e9
		q.solid[1] = -9999.0
		q.stale = true

## Two who are about nothing much stop and talk.
static func _meet(v: Place) -> void:
	if v.net == null: return
	var F := v.who.filter(func(q): return q.st == "stay" and q.post == null and not q.talk and q.spot != null and not q.sits and (q.spot.role == "" or randf() < 0.3))
	if F.size() < 2: return
	var a: Soul = F.pick_random()
	F.erase(a)
	F.sort_custom(func(p, q): return Vector2(p.x - a.x, p.z - a.z).length() < Vector2(q.x - a.x, q.z - a.z).length())
	var b: Soul = F[0]
	if Vector2(a.x - b.x, a.z - b.z).length() > 40.0: return
	for i in 9:
		var u := i * 0.7
		var x := a.x + sin(u) * 1.35
		var z := a.z + cos(u) * 1.35
		if not v.net.is_free(x, z) or not v.net.clear(Vector2(a.x, a.z), Vector2(x, z)) or not _room(b, x, z, a): continue
		a.t = 40.0
		a.spot = _here(a.x, a.z, u)
		_take(a, "")
		_go(b, _here(x, z, u + PI))
		b.t = 16.0 + randf() * 8.0
		a.mate = b
		b.mate = null
		return

## Whether nobody else stands there, or is on his way there.
static func _room(q: Soul, x: float, z: float, but: Soul = null, near := 0.65) -> bool:
	for o in q.v.who:
		if o == q or o == but: continue
		if o.st == "stay" and Vector2(o.x - x, o.z - z).length() < near: return false
		if o.spot and Vector2(o.spot.x - x, o.spot.z - z).length() < near: return false
	return true

static func _here(x: float, z: float, yaw: float) -> Spot:
	var s := Spot.new()
	s.x = x
	s.z = z
	s.yaw = yaw
	return s

static func _floor(q: Soul) -> float:
	if q.more.has("ice"): return Frost.top(q.x, q.z, 1.2)      # he sits out on the ice, at a hole (Gamli)
	if q.x > Land.UNDER: return Cave.stands(q.x, q.z)
	if q.more.has("beat") and q.more.has("y"):      # his round is up on the wall: where two stretches meet there may be no floor under him for a step
		var up := Things.slab_at(q.x, q.z, q.more.y + 0.2)
		return up if up > q.more.y - 1.5 else q.more.y
	return maxf(Land.height(q.x, q.z), Things.slab_at(q.x, q.z, q.y + 0.2 if q.y else Land.height(q.x, q.z) + 0.8))

static func _one(q: Soul, dt: float, h: Hero) -> void:
	var dx := h.p.x - q.x
	var dz := h.p.z - q.z
	q.d = Vector2(dx, dz).length()
	var goes := 0.0
	var want := q.yaw
	if q.st == "walk" and q.talk:      # spoken to on the way: he stands and turns to him, and goes on afterwards
		want = atan2(dx, dz)
		if q.d > 5.0: q.talk = 0
	elif q.st == "walk":
		goes = _walk(q, dt, atan2(dx, dz))
		if q.st == "walk": want = _way(q)
		if q.held > 0.0 and q.held < 2.2: want = atan2(dx, dz)
	else:
		q.t -= dt
		var s := q.spot
		if s: want = s.yaw
		if q.talk:
			if not q.sits: want = atan2(dx, dz)
			if q.d > 5.0: q.talk = 0
		elif q.d < 3.4 and not Ch1.riting() and s and not s.sit and s.bed == null and s.work == "" and s.clip == "" and not (q.mate and q.mate.d < 6.0): want = atan2(dx, dz)
		if q.t < 0.0 and s and (s.bed != null and _phase() == "night" or s.sit and _wet()): q.t = 12.0
		if q.t < 0.0 and not q.talk and not _turned:
			_turned = true
			q.mate = null
			_go(q, _pick(q))
	if q.st == "walk" or q.spot == null or not q.spot.sit: q.eats = _meal(q) and q.i % 3 != 1
	q.sits = q.st == "stay" and q.spot != null and q.spot.sit and not (q.eats and _meal(q))
	# he who eats on his feet stands before the log, not in it
	if q.st == "stay" and q.spot != null and q.spot.sit:
		var fore := move_toward(q.fore, 0.0 if q.sits else 0.42, dt * 0.9)
		q.x = q.spot.x + sin(q.spot.yaw) * fore
		q.z = q.spot.z + cos(q.spot.yaw) * fore
		q.fore = fore
	else: q.fore = 0.0
	if q.st == "stay" and q.spot != null and q.spot.role == "" and not q.spot.sit and q.spot.bed == null and q.post == null and q.d < 60.0: _off_the_wall(q, dt)      # stopped for a word in a doorway: not in the post
	q.yaw += wrapf(want - q.yaw, -PI, PI) * (1.0 - exp(-(7.0 if q.st == "walk" else 4.0) * dt))
	if q.due == 0.0 or goes > 0.0 and q.d < 18.0: q.level = _floor(q)      # further off as often as he is drawn
	q.y = q.level if absf(q.y - q.level) > 1.5 else q.level + (q.y - q.level) * exp(-12.0 * dt)
	q.speed = goes + (q.speed - goes) * exp(-10.0 * dt)
	var lies := q.st == "stay" and q.spot != null and q.spot.bed != null
	q.solid[0] = q.x
	q.solid[1] = q.z if q.d < 30.0 and not lies else -9999.0
	q.solid[3] = q.y + 1.8
	q.solid[4] = q.y - 0.5
	_show(q, dt, h, lies)

static func _way(q: Soul) -> float:
	var to := _aim(q)
	return atan2(to.x - q.x, to.y - q.z)

## Where he sets his foot: the next corner of his way. Whoever has been pushed aside first comes back to his line, a pace on; straight at a corner six metres off he went through a bench beside the way (Brynjasmark).
static func _aim(q: Soul) -> Vector2:
	var to := q.path[q.pi]
	if q.pi < 1: return to
	var at := Vector2(q.x, q.z)
	var on := Geometry2D.get_closest_point_to_segment(at, q.path[q.pi - 1], to)
	return to if on.distance_squared_to(at) < 0.015 else on.move_toward(to, 0.8)

## A step along the way; he waits for the hero to pass, or goes round him if he does not. Gives back how fast he went.
static func _walk(q: Soul, dt: float, to_him: float) -> float:
	if q.pi >= q.path.size():
		q.st = "stay"
		q.t = 2.0
		return 0.0
	var s := 2.6 if _wet() and q.spot and q.spot.sit else q.pace
	var want := _way(q)
	var ahead := q.d < 1.25 and absf(wrapf(to_him - want, -PI, PI)) < 0.8
	q.held = q.held + dt if ahead else 0.0
	if ahead and q.held < 2.2: return 0.0
	if absf(wrapf(want - q.yaw, -PI, PI)) > 1.1: s *= 0.35
	var l := q.path[q.pi].distance_to(Vector2(q.x, q.z))
	var m := minf(l, s * dt)
	if l > 1e-4:
		var u := Vector2(q.x, q.z).direction_to(_aim(q))
		q.x += u.x * m
		q.z += u.y * m
	if q.d < 40.0:
		_give_way(q, dt)
		if q.pi < q.path.size() - 1 or l > 0.8: _off_the_wall(q, dt)      # his place itself may be against a wall
	if l - m < 0.08 or l < 0.3 and q.pi < q.path.size() - 1:      # a corner need only be come near: he may have been pushed off it
		q.pi += 1
		if q.pi >= q.path.size():
			q.st = "stay"
			q.path = PackedVector2Array()
			q.load = ""
			_take(q, q.spot.tool if q.spot else "")
	return m / maxf(dt, 1e-4)

## Somebody is in his way: he goes by on the right of him.
static func _give_way(q: Soul, dt: float) -> void:
	for o in q.v.who:
		if o == q or absf(o.x - q.x) > 0.8 or absf(o.z - q.z) > 0.8 or absf(o.y - q.y) > 1.0: continue
		var by := Vector2(q.x - o.x, q.z - o.z)
		var d := by.length()
		if d > 0.75: continue
		var a := _way(q) if q.pi < q.path.size() else q.yaw
		var right := Vector2(-cos(a), sin(a))
		if o.st == "walk" and q.i < o.i and absf(wrapf(o.yaw - a, -PI, PI)) < 1.2: right = -right      # the same way both: one to each side
		var to := (right + (by / d if d > 0.05 else right) * 0.6).normalized() * minf(1.1, (0.75 - d) * 4.0) * dt
		if (q.v.net == null or q.v.net.is_free(q.x + to.x, q.z + to.y)) and not _to_a_wall(q, to) and not _astray(q, to):
			q.x += to.x
			q.z += to.y
		return

## Whether he would come more than an arm's length off his way: in a throng one step aside follows another.
static func _astray(q: Soul, to: Vector2) -> bool:
	if q.pi < 1 or q.pi >= q.path.size(): return false
	var at := Vector2(q.x, q.z)
	var then := Geometry2D.get_closest_point_to_segment(at + to, q.path[q.pi - 1], q.path[q.pi]).distance_to(at + to)
	return then > 0.6 and then > Geometry2D.get_closest_point_to_segment(at, q.path[q.pi - 1], q.path[q.pi]).distance_to(at)

## Whether such a step aside would bring him nearer a wall than a shoulder's breadth: two who meet in a doorway wait for each other, neither goes into the post.
static func _to_a_wall(q: Soul, to: Vector2) -> bool:
	var at := Vector2(q.x, q.z)
	for w in Things.walls_near(q.x, q.z):
		if w[5] < q.y + 0.4 or w[6] > q.y + 1.2: continue
		var a := Vector2(w[0], w[1])
		var b := Vector2(w[2], w[3])
		var then := Geometry2D.get_closest_point_to_segment(at + to, a, b).distance_to(at + to)
		if then < w[4] + 0.16 and then < Geometry2D.get_closest_point_to_segment(at, a, b).distance_to(at): return true
	return false

## Whoever has been pushed off his line keeps a shoulder's breadth from walls and posts as he goes on: three abreast do not go through a corner.
static func _off_the_wall(q: Soul, dt: float) -> void:
	for w in Things.walls_near(q.x, q.z):
		if w[5] < q.y + 0.4 or w[6] > q.y + 1.2: continue
		var at := Vector2(q.x, q.z)
		var by := at - Geometry2D.get_closest_point_to_segment(at, Vector2(w[0], w[1]), Vector2(w[2], w[3]))
		var short: float = w[4] + 0.12 - by.length()
		if short <= 0.0 or by.length() < 0.01: continue
		by = by.normalized() * minf(short, dt * 1.6)
		q.x += by.x
		q.z += by.y
	for o in Things.near(q.x, q.z):
		if o.size() > 5 and o[5] == "folk" or o[3] < q.y + 0.4 or o[4] > q.y + 1.2: continue
		var by := Vector2(q.x - o[0], q.z - o[1])
		var short: float = o[2] + 0.07 - by.length()
		if short <= 0.0 or by.length() < 0.01: continue
		by = by.normalized() * minf(short, dt * 1.6)
		q.x += by.x
		q.z += by.y

## Behind the eye, or well aside of what it sees: only his shadow may show.
static func _unseen(q: Soul) -> bool:
	if q.d < 5.0: return false
	var to := Vector3(q.x, q.y + 1.0, q.z) - _eye
	return to.dot(_ahead) < 0.40 * to.length() - 1.0

## His figure. Where he is and which way he faces is new in every picture, however far off; his limbs are worked out anew the more seldom the smaller he is in the picture, and glide from one pose to the next (src/glide.gd).
## Until 2026-12-31 he stood still between two of them, place and all, for 0.03 to 0.12 s (Robin: "their frame rate seem to be a lot lower ... making me a bit nauseous to look at").
static func _show(q: Soul, dt: float, h: Hero, lies: bool) -> void:
	q.fig.visible = q.d < SEEN
	if not q.fig.visible: return
	q.due += dt
	if q.d < 18.0: _near += 1
	var at := Vector3(q.x, q.y, q.z)
	var m := Man.of(q.fig)
	if q.due + dt * 0.5 < q.every and lies == q.lay and (not q.out or _unseen(q)):
		m.glide(dt, at, q.yaw)
		return
	var out := _unseen(q)
	var want := 0.12 if out else Glide.every(Glide.far(q.fig, at)) * q.turn
	if _throng > 8 and q.d > 6.0: want = maxf(want, 0.015)      # Skuggaby's market with everybody out
	q.every = want if out or q.out else Glide.eased(q.every, want, q.due)
	q.out = out
	q.lay = lies
	m.paces(0.0 if out else q.every, dt, at, q.yaw)
	if lies: _in_bed(q)
	else:
		var o := _asked(q, h, q.d < Man.NEAR)
		if q.more.has("rod"): (q.more.rod as Fisher).tick(q.due, o)      # he sits and fishes
		Man.worker(q, q.due, h, o)
	q.due = 0.0

static func _in_bed(q: Soul) -> void:
	var b: Dictionary = q.spot.bed
	var m := Man.of(q.fig)
	m.ask()
	m.p = Vector3(b.x + sin(b.a) * 0.9, b.y + 0.55, b.z + cos(b.a) * 0.9)
	m.yaw = b.a
	m.tilt = -PI / 2.0
	m.clip = "lie"
	m.reach_r = Hero.LIE.R
	m.reach_l = Hero.LIE.L
	m.rate = 0.5
	m.rigid = true
	m.tick(q.due)

## What Man is told of him: what he is at, whom he looks at. Him who speaks with him, the one he stands and talks with, and whoever comes near, a while at a time.
static func _asked(q: Soul, h: Hero, near: bool) -> Dictionary:
	var s := q.spot if q.st == "stay" else null
	var him := h.p + Vector3(0, 1.62, 0)
	var o := {"v": q.speed, "far": not near, "sit": q.sits, "rate": 0.35, "load": "torch" if Watch.burns(q) else q.load, "held": q.held > 0.0}
	var level := q.level
	if q.x > Land.UNDER: o.floor = Cave.stands
	elif absf(level - Land.height(q.x, q.z)) > 0.03: o.floor = func(_x: float, _z: float) -> float: return level
	var bowl: bool = s != null and s.sit and not q.sits and q.d < 60.0
	if bowl != q.bowl:
		q.bowl = bowl
		Supper.bowl(q.fig, bowl)
	if s and not q.talk:
		o.work = s.work
		if s.clip: o.clip = s.clip
		if s.sit and not q.sits:
			o.clip = "eat"
			o.rate = 0.7
		if s.work == "split" and q.d < 40.0: o.hit = func() -> void:
			Bits.burst("chip", Vector3(q.x + sin(q.yaw) * 0.85, q.y + 0.62, q.z + cos(q.yaw) * 0.85), 5)
			if q.d < 26.0: Snd.at("chop", Vector3(q.x, q.y + 0.6, q.z), 0.35)
		if q.n == AslaksYard.HIS and s.work == "knock" and q.d < 60.0: o.hit = AslaksYard.strikes.bind(q)
	var mate := q.mate
	if mate == null:
		for w in q.v.who: if w.mate == q: mate = w
	if q.talk:
		o.who = him
		o.talk = "says"
	elif mate and mate.st == "stay" and q.st == "stay" and Vector2(mate.x - q.x, mate.z - q.z).length() < 2.4:
		o.who = Vector3(mate.x, mate.y + 1.62, mate.z)
		o.talk = "says" if int(_clock / 5.0) % 2 == (0 if q.i < mate.i else 1) else "hears"
	else:
		q.eye -= q.due
		q.nod -= q.due
		var seen := q.d < 7.0 and absf(wrapf(atan2(h.p.x - q.x, h.p.z - q.z) - q.yaw, -PI, PI)) < 1.8
		var busy := s != null and s.work != ""
		if q.d > 25.0: q.greeted = false
		if seen:
			if q.eye < (-7.0 if busy else -3.5): q.eye = 2.2 + randf() * 2.0
			if q.eye > 0.0 or q.d < 3.4 and not busy: o.who = him
			if q.d < 4.2 and not q.greeted and not busy and not q.sits and q.st == "stay":
				q.greeted = true
				q.nod = q.fig.span("greet")
			if q.role in ["merchant", "salt", "trader"] and s and not busy and q.d < 5.0: o.talk = "says"
		if q.nod > 0.0 and q.st == "stay" and not q.sits:
			o.clip = "greet"
			o.erase("talk")
	if q.v.i == 0: Rite.asks(q, o)
	return o

# ---------------------------------------------------------------- what the others ask for

static func by_name(n: String) -> Variant:
	for q in list: if q.n == n: return q
	return null

## The one he stands before, to talk to. Where several stand together it is whom he looks at (yaw), and before the others whoever wants something of him (asks): a hand's breadth
## nearer is nothing he can see.
static var had = null      ## the one the bubble is over: they may go a little further before he loses them, or it came and went as he followed somebody
static func near(p: Vector3, yaw: Variant = null, asks := []) -> Variant:
	var best: Soul = null
	var m := INF
	for q in list:
		if q.d >= (3.3 if q == had else 2.6) or absf(q.y - p.y) >= 1.4 or q.st == "stay" and q.spot != null and q.spot.bed != null: continue
		var d: float = q.d - (0.5 if q == had else 0.0)
		var off := 1.0 if yaw == null else cos(angle_difference(yaw, atan2(q.x - p.x, q.z - p.z)))
		d += (1.0 - off) * 1.4
		if q in asks: d -= 0.9 * smoothstep(0.70, 0.95, off)      # one with a mark comes first only when he faces that one: Bergljot at his side answered for Grima before him (Roy)
		if d < m:
			m = d
			best = q
	return best

## Who lies asleep that near, or null.
static func asleep(p: Vector3) -> Variant:
	for q in list: if q.d < 2.4 and absf(q.y - p.y) < 1.4 and q.st == "stay" and q.spot != null and q.spot.bed != null: return q
	return null

## Whether anybody is that near a place, for the doors.
static func is_near(x: float, z: float, r: float) -> bool:
	for q in list:
		if q.d < 95.0 and absf(q.x - x) < r and absf(q.z - z) < r: return true
	return false

## Who is about, by squares of four metres, for whoever asks it of hundreds of places at once (a city's doors).
static func about() -> Dictionary:
	var C := {}
	for q in list:
		if q.d < 95.0: C.get_or_add(Vector2i(floori(q.x / 4.0), floori(q.z / 4.0)), []).append(q)
	return C

static func is_near_in(C: Dictionary, x: float, z: float, r: float) -> bool:
	for i in range(floori((x - r) / 4.0), floori((x + r) / 4.0) + 1):
		for j in range(floori((z - r) / 4.0), floori((z + r) / 4.0) + 1):
			for q: Soul in C.get(Vector2i(i, j), []):
				if absf(q.x - x) < r and absf(q.z - z) < r: return true
	return false

static func of(place := 0) -> Array:
	return list.filter(func(q): return q.v.i == place)

## Stands one somewhere, at once, until release; send: he goes there.
## He goes from here for good: with the hero, say.
static func leaves(n: String) -> void:
	var q: Variant = by_name(n)
	if q == null: return
	q.n = ""
	q.fig.visible = false
	q.d = 1e9
	q.solid[1] = -9999.0
	q.v.who.erase(q)
	if had == q: had = null

static func put(n: String, x: float, z: float, yaw := 0.0) -> void:
	var q: Variant = by_name(n)
	if q == null: return
	q.post = _here(x, z, yaw)
	if q.v.laid: _stand_at(q, q.post)

static func send(n: String, x: Variant = null, z := 0.0, yaw := 0.0) -> void:
	var q: Variant = by_name(n)
	if q == null: return
	q.post = null if x == null else _here(x, z, yaw)
	if q.v.laid: _go(q, _pick(q))

## A village's people go back to their day.
## After a rite they eat together by the fire, whatever the hour and the weather.
static func feast(place: int, long: float) -> void:
	_feast = place
	_feast_till = _clock + long

static func _feasts(q: Soul) -> bool: return _clock < _feast_till and q.v.i == _feast
static func _meal(q: Soul) -> bool: return _phase() in ["noon", "dawn"] or _feasts(q)

static func release(place := 0) -> void:
	for q: Soul in of(place):
		if q.v.net == null: continue
		q.post = null
		q.t = randf() * 6.0
