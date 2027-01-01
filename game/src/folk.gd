class_name Folk
extends Node3D
## The people of the villages and how their days go (Robin, 2026-11-10 and 2026-11-15: they have patterns of things to do, not crowded, spread out, some together).
## Names and callings are the game's own world's; what they say is the lore's (src/ch1.gd). Since 2026-12-31 they go on errands: what each is about is src/errand.gd's to choose out of the table in src/acts.gd, by what
## stands in the village (src/uses.gd, src/offers.gd). Up at dawn, each by a clock of his own; work, a meal in the middle of the morning, a rest at noon, supper by the fire; then home, and to bed. Here is who they are, how they
## walk and stand, and what goes before any errand: a post, the rite, a feast, the night. How they move is Man.worker's (src/man.gd), how they find their way Net's (src/net.gd).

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

const LIKE := {"fisherman": "fisher", "salt": "merchant", "trader": "merchant"}      ## who has a house by whose craft, when there is none of his own

const PASS := 1.4                 ## seconds two who meet look at each other
const RUNS := 3.1                 ## metres a second a child goes at play
const AWAKE := 190.0              ## metres from him at which a village comes to life
const SEEN := 150.0

const Spot := Errand.Place       ## a place to be at

class Soul:
	var n := ""
	var role := ""
	var woman := false
	var more := {}                ## what else his water says of him (of_place)
	var i := 0
	var v: Place
	var e: Errand.One = null     ## as the runner of the errands knows him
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
	var tall := 1.0               ## against a grown man: a child is 0.6 to 0.75
	var speed := 0.0
	var held := 0.0               ## how long he has waited for the hero to pass
	var eye := 0.0                ## while over 0 he looks at the hero
	var greeted := false
	var nod := 0.0
	var hood := false             ## he has drawn it up against the rain
	var by: Soul = null           ## whom he nods to as they pass, and for how long yet
	var by_t := 0.0
	var aims := Vector2.ZERO     ## where he sets his foot (_aim), worked out once a frame
	var alone := 0.0             ## so many seconds nobody can come near him: as far off as the nearest was
	var lay_up := 0.0             ## how much higher than a bench the seat is he sits on
	var due := 0.0                ## seconds since his figure was posed last,
	var fully := false            ## near enough for his feet and his hands (WHOLE)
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
	var ground: Errand.Ground = null      ## what there is to do, and who is at what
	var spots: Array[Spot] = []   ## all places out of doors and at work, for whoever asks
	var fire: Array[Spot] = []    ## round the fire outdoors
	var home: Array[Spot] = []    ## by the hearths
	var eve: Array[Spot] = []     ## in a town: by the doors and stalls a street's lantern shines on, where they stand and talk before they go home
	var on := false
	var t := 3.0
	var task := -1
	var laid := false             ## the net is there and the spots are chosen
	var jobs: Array[Callable] = []      ## what is still to be laid, a few milliseconds a frame

static var it: Folk
static var list: Array[Soul] = []
static var _places: Array[Place] = []
static var _throng := 0      ## how many stood within 18 m of him in the last frame, and how many are counted in this one
static var _near := 0
static var _was := ""
static var _was_wet := false
static var _turned := false       ## one a frame finds his way, no more
static var _clock := 0.0

# ---------------------------------------------------------------- who they are

static func start() -> void:
	it = Folk.new()
	Main.it.add_child(it)
	list = []
	_places = []
	_was = ""
	UiSays.hush = func() -> bool: return Murmurs.who != null      # what people say in passing and what one says beside him at the water (src/ui/says.gd): never both at once
	_feast_till = -1.0
	Fair.forget()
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
	for v in _places: _children(v)
	Households._had = {}
	for v in _places:
		_households(v)
		_roles(v)

## The children of a village, whose they are and what they are called (Lorne, LD: text/life.json). They come after the grown, so that nobody else is another for them; and there are none where he may come to raid (RaidPlaces).
static func _children(v: Place) -> void:
	if v.i >= 50 or RaidPlaces.ids().has(v.p.get("key", "")): return
	for c: Dictionary in Text.file("life").children.who:
		var kin := v.who.filter(func(w: Soul) -> bool: return w.n in c.of)
		if kin.is_empty() or v.p.name != c.at and not v.p.has("key"): continue
		_born(v, v.who.size(), [c.name, "child", c.girl, {"child": int(c.age), "calling": "%s's %s" % [kin[0].n, "girl" if c.girl else "boy"]}])
		var q: Soul = v.who[-1]
		q.home = kin[0].home
		for w: Soul in kin:
			q.e.kin.append(w.e)
			w.e.young.append(q.e)

## Whoever else lives there (src/households.gd): the last of a village's people, for the same reason.
static func _households(v: Place) -> void:
	for who: Array in Households.of(v):
		_born(v, v.who.size(), who)
		var q: Soul = v.who[-1]
		q.home = who[3].home
		q.more.erase("home")
		if q.more.has("child"):
			for w: Soul in v.who:
				if not w.n in q.more.kin: continue
				q.e.kin.append(w.e)
				w.e.young.append(q.e)

## Who minds a stall beside those who trade: the grown of their houses, and a child that is old enough. And the two who sit longest by the fire of an evening: grown, of an age to, and not those with the smallest children.
static func _roles(v: Place) -> void:
	for q in v.who:
		if q.at or q.post or q.more.has("beat") or Acts.among(q.e.tags, ["trade"]) or q.more.get("child", 99) < 9 or q.role in ["elder", "smith"]: continue
		if not v.who.any(func(w: Soul) -> bool: return w != q and _same(w.home, q.home) and w.home != null and w.at == null and Acts.among(w.e.tags, ["trade"])): continue
		q.e.tags.append("counter")
		Errand.plan(q.e)
	var late := v.who.filter(func(q: Soul) -> bool: return not q.more.has("child") and q.role != "elder" and not q.post and not q.more.has("beat") and not q.more.has("late") and q.n != AslaksYard.HIS and q.e.young.is_empty())
	late.sort_custom(func(a: Soul, b: Soul) -> bool: return fposmod(a.i * 0.618, 1.0) < fposmod(b.i * 0.618, 1.0))
	for q: Soul in late.slice(0, 2 if v.who.size() > 5 else 0):
		q.e.owl = true
		q.e.bed_at = 23.0 - q.e.shift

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
	if who.size() > 3: q.more = who[3].duplicate()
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
	q.e = Errand.One.new()
	q.e.who = q
	q.e.n = q.n
	q.e.seed_ = v.i * 31 + i * 7 + 3
	q.e.tags = PackedStringArray([q.role, "woman" if q.woman else "man"])
	q.tall = q.fig.size
	if q.more.has("child"):
		var small: bool = q.more.child < 8
		q.e.tags = PackedStringArray(["child", "small" if small else "big"])
		q.e.up_at = 6.2 if small else 5.9
		q.e.bed_at = 20.2 if small else 20.8
		q.pace = 1.12 if small else 1.28
		q.solid[2] = 0.22
	if q.role == "elder" or q.n in Acts.OLD: q.e.tags.append("old")
	if q.at:
		q.e.tags.append("keeper")
		q.e.mine = q.at
		q.at.is_ = "mine"
	Errand.plan(q.e)
	q.solid[6] = list.size()
	Things.movers.append(q.solid)
	v.who.append(q)
	list.append(q)

static func _looks(q: Soul, rnd: RandomNumberGenerator) -> Dictionary:
	if q.more.has("child"): return _child(q, rnd)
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

## A child's clothes, cut like the grown ones' (src/young.gd; the figures and heads are Graham's): barefoot for the small ones, but for the north, where they are sewn into fur.
static func _child(q: Soul, rnd: RandomNumberGenerator) -> Dictionary:
	var small: bool = q.more.child < 8
	var one := v_first(q)
	var head := "head_%s_%d" % ["girl" if q.woman else "boy", 1 if one else 2]
	var body := "dress" if q.woman else "tunicA" if small else "tunicB"
	var wear := [head, head + "_hair", body, "armsF" if q.woman else "arms"]
	if q.woman: wear.append("dress_shift")
	else: wear.append_array([body + "_trim", "trousers"])
	if not small: wear.append("boots")
	var tint := {body: Color(DYE[(q.i * 3 + q.v.i) % DYE.size()]).lightened(0.06), body + "_trim": Color(TRIM[rnd.randi() % TRIM.size()])}
	if not q.woman: tint.trousers = Color(LEG[rnd.randi() % LEG.size()])
	var o := {"file": "child" if small else "youth", "wear": wear, "tint": tint, "tall": 0.96 + 0.02 * (int(q.more.child) - (6 if small else 9))}
	if float(Waters.it.get("snow", 0.0)) > 0.5:
		wear.erase("boots")
		wear.append_array(Garb.PIECE.furBoots.on)
		for m: String in [body, body + "_trim", "dress_shift"]: wear.erase(m)
		wear.append_array(Garb.PIECE.reindeerCoat.on)
		if one: wear.append_array(Garb.PIECE.reindeerHood.on)
	elif rnd.randf() < 0.45: o.hat = "life_%s_%d" % ["kerchief" if q.woman else "cap", 1 + rnd.randi() % 4]
	return o

## Whether he is the first girl, or the first boy, of his village (or the third): the second has the other head.
static func v_first(q: Soul) -> bool: return q.v.who.filter(func(w: Soul) -> bool: return w.more.has("child") and w.woman == q.woman).size() % 2 == 0

## Those who stand watch or walk the wall have an iron cap or a hood on, by turns; the jarl's men off duty go bare-headed (Murray, AD).
static func _on_watch(q: Soul, wear: Array, tint: Dictionary, head: String) -> void:
	if q.role == "guard" and q.i % 3:
		wear.append("ironCap")
		return
	wear.erase(head + "_hair")
	var up := Garb.up(wear)
	wear.append_array(up)
	tint[up[0]] = Garb.colour("soot" if q.role == "guard" else "walnut").darkened(0.12)      # never red over a red coat: with his white beard he was Father Christmas

## In the north they are dressed for it (the choice of who wears what is mine): coats of reindeer or a cloak of heavy wool over home's own cut, hoods, bound legs, boots with the fur inside.
## Those who stand by a fire all day are bare-headed, and every third besides, so that there are faces and hair to see in a lane.
const FURS := ["reindeerCoat", "trollCoat"]
static func _warm(q: Soul, wear: Array, tint: Dictionary, body: String, head: String) -> void:
	var long := body == "dress" or body == "robe"
	var on := func(p: String, dye := "") -> void:
		var L: Array = Garb.PIECE[p].on if Garb.PIECE.has(p) else Garb.up(wear) if p == "woolHoodUp" else Garb.PLAIN[p]
		wear.append_array(L)
		if dye: tint[L[0]] = Garb.colour(dye)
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

## The ground under a house and its chambers.
static func _under(o: Dictionary) -> Rect2:
	var box := Houses.box({"x0": o.x - o.w / 2.0, "x1": o.x + o.w / 2.0, "z0": o.z - o.d / 2.0, "z1": o.z + o.d / 2.0, "a": o.get("a", 0.0)})
	for r: Dictionary in _rooms.get(Vector2(o.x, o.z), []): box = box.merge(Houses.box(r))
	return box

## Houses by squares of 16 m. Each of the great town's hundred hearths went through every house, and each house through every bench in the south: the game stood still for a second as Undergate woke.
static func _by_squares(lots: Array) -> Dictionary:
	var by := {}
	for o: Dictionary in lots:
		var box := _under(o)
		for i in range(floori(box.position.x / 16.0), floori(box.end.x / 16.0) + 1):
			for j in range(floori(box.position.y / 16.0), floori(box.end.y / 16.0) + 1): by.get_or_add(Vector2i(i, j), []).append(o)
	return by

## The houses in which something is, out of those squares.
static func _round_it(by: Dictionary, b: Dictionary) -> Array:
	return by.get(Vector2i(floori(b.x / 16.0), floori(b.z / 16.0)), []).filter(func(o: Dictionary) -> bool: return _in(o, b))

static func _beds_in(o: Dictionary) -> int:
	var box := _under(o)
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
	var homes := []
	for q in v.who: if q.home != null and not homes.any(func(h: Variant) -> bool: return _same(h, q.home)): homes.append(q.home)
	var men: Array = Data.home().v_things.filter(func(o: Dictionary) -> bool: return o.n == "practice" and _is_of(p, o)).map(func(o: Dictionary) -> Array: return ["practice", o.x, o.z, o.a])
	var what := Offers.now(box, l, homes, _lots(p), on[0], {"town": p.get("role") == "town", "mid": Vector2(p.focus[0], p.focus[1]), "pier": p.get("pier"), "altar": p.get("altar"), "solids": on[1], "things": men,
		"boats": Data.home().v_boats.filter(func(b: Dictionary) -> bool: return box.grow(6.0).has_point(Vector2(b.x, b.z)))})
	v.task = WorkerThreadPool.add_task(func() -> void:
		v.net = Net.new(l, box, on[0], on[1], on[2], on[3], Vector2(p.focus[0], p.focus[1]))
		v.ground = Offers.lay(v.net, what), false, "the ground of " + p.name)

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

## The net is there: what is left to lay of his village, in small pieces, since the land and the things answer on the main thread only. A few milliseconds of it a frame (_lay_on).
static func _woken(v: Place) -> Array[Callable]:
	var L := _spots(v)
	L.append(_angles.bind(v))
	L.append(_grounds.bind(v))
	L.append(func() -> void: Traces.hang(_things_of(v), Play.S.day.t > 9.0 and Play.S.day.t < 17.4 and not _wet()))
	for q in v.who: L.append(_wakes.bind(q))
	L.append(func() -> void: for t: Errand.Thing in v.ground.stalls: Traces.cover(t.n, t.at, _minded.bind(v, t)))
	return L

## Whether somebody stands or sits behind a stall.
static func _minded(v: Place, t: Errand.Thing) -> bool:
	for p: Spot in t.kin:
		if p.is_ in ["behind", "stool"] and v.who.any(func(q: Soul) -> bool: return q.st == "stay" and absf(q.x - p.x) < 0.9 and absf(q.z - p.z) < 0.9): return true
	return false

const LAYS := 2500      ## millionths of a second of a frame that go to it

static func _lay_on(v: Place) -> void:
	var from := Time.get_ticks_usec()
	while v.jobs and Time.get_ticks_usec() - from < LAYS: v.jobs.pop_front().call()
	v.laid = v.jobs.is_empty()

static func _grounds(v: Place) -> void:
	var g := v.ground
	for q: Array in [["logs", v.fire], ["hearth", v.home], ["eve", v.eve]]:
		g.has[q[0]] = q[1]
		for s: Spot in q[1]: s.is_ = q[0]
	g.mid = Vector2(v.p.focus[0], v.p.focus[1])
	var free := v.who.filter(func(q: Soul) -> bool: return not Acts.among(q.e.tags, ["keeper", "arms"])).size()      # who keeps a stall of his own is there anyhow, most of him behind his goods
	g.aim = clampi(roundi(free * (0.45 if v.p.get("role") != "town" else 0.25)), 1, 8)
	_stools(v)
	Errand.neighbours(g)
	for k: String in g.has: if not k in ["logs", "hearth"]: for s: Spot in g.has[k]: v.spots.append(s)
	g.leaves = func(what: String, at: Spot, o: Errand.One) -> void: _left(v, what, at, o)
	for q in v.who:
		q.e.home = q.home
		if q.post == null and not q.more.has("beat"): g.who.append(q.e)

## A stool behind every stall, to one side of where he stands who sells.
static func _stools(v: Place) -> void:
	for p: Spot in v.ground.has.get("behind", []).duplicate():
		for off: Vector2 in [Vector2(0.86, -0.36), Vector2(-0.86, -0.36), Vector2(0.86, -0.7), Vector2(-0.86, -0.7), Vector2(0.0, -0.95)]:
			var at := Vector2(p.x, p.z) + off.rotated(-p.yaw)
			if not v.net.is_free(at.x, at.y): continue
			var s := _here(at.x, at.y, p.yaw)
			s.sit = true
			s.thing = p.thing
			s.thing.kin.append(s)
			Things.put("stool", at.x - sin(s.yaw) * 0.12, at.y - cos(s.yaw) * 0.12, {"ry": s.yaw})
			Offers.add(v.ground, "stool", s)
			break

## Where one can sit with a rod (src/shoals.gd): the end of the jetty first, then its sides, else the shore. The land answers it only on the main thread, so it is asked as the village wakes.
static func _angles(v: Place) -> void:
	if v.net == null or not v.who.any(func(q: Soul) -> bool: return Acts.among(q.e.tags, ["sea"])): return
	for i in 3:
		var s := Shoals.stands_at(v.p.focus[0], v.p.focus[1], 45.0, i)
		if s.is_empty(): return
		var k := v.net.near(s.x, s.z, 1.6)
		if k < 0: continue
		var p := Errand.Place.new()
		p.x = s.x
		p.z = s.z
		p.yaw = s.yaw
		p.more = s
		if not v.net.is_free(s.x, s.z): p.from = v.net.place(k)
		Offers.add(v.ground, "angle", p)

## His rod, float and line (src/fisher.gd) while he is at such a place: they come and go with him.
static func _rod(q: Soul, o := {}) -> void:
	var at: Dictionary = q.spot.more if q.fig.visible and not q.more.has("rod") and q.st == "stay" and q.spot != null and not o.is_empty() else {}
	var f: Fisher = q.more.get("angle")
	if f and (not at.has("to") or f.place != at):
		f.stop()
		q.more.erase("angle")
		f = null
	if not at.has("to"): return
	if f == null:
		f = Fisher.new(q.fig, at)
		q.more.angle = f
	f.tick(q.due, o)

func _exit_tree() -> void:
	Murmurs.forget()
	Fair.forget()
	for v in _places:
		if v.task >= 0: WorkerThreadPool.wait_for_task_completion(v.task)
		v.task = -1
		v.jobs.clear()
		for q in v.who:          # they hold on to one another: let go, or every load leaves a village behind in the memory
			if q.more.has("angle"):
				q.more.angle.stop()
				q.more.erase("angle")
			if q.more.has("rod"): q.more.erase("rod")
			if q.e:
				Errand.drop(v.ground, q.e)
				q.e.who = null
				q.e.kin = []
				q.e.young = []
			q.e = null
			q.v = null
			q.mate = null
			q.by = null
		v.ground = null
		v.who = []

static func _spots(v: Place) -> Array[Callable]:
	var L: Array[Callable] = []
	var p := v.p
	var f := Vector2(p.focus[0], p.focus[1])
	var lots := _lots(p)
	var by := _by_squares(lots)
	var looks := {}      # which way each door looks: a house's first need not be on its front (a smithy with its back to the yard: they stood inside its wall)
	for d in Village.doors: looks[Vector2(d.x, d.z)] = d.a
	for o: Dictionary in lots:
		if o.get("door") and not o.get("ruin") and not o.get("only"): L.append(_by_door.bind(v, o, looks.get(Vector2(o.door.x, o.door.z), o.get("a", 0.0))))
	L.append(func() -> void:
		for q: Array in p.get("market", []):
			if v.net.is_free(q[0], q[1]):
				var s := _here(q[0], q[1], q[2])
				Offers.add(v.ground, "stroll", s)
				if _lantern_near(s): v.eve.append(_here(q[0], q[1], q[2])))
	for l: Dictionary in Village.lamps: if l.get("night"): L.append(func() -> void: if v.eve: _two_under(v, l))
	# round the fire of an evening: on the logs first, then on the ground between them; and by the hearths
	var outdoors := Village.fires.filter(func(q): return q.high < 0.2 and _is_of(p, q, 70.0))
	outdoors.sort_custom(func(a, b): return Vector2(a.x, a.z).distance_to(f) < Vector2(b.x, b.z).distance_to(f))
	if outdoors: L.append(_on_logs.bind(v, outdoors[0]))
	var seats := {}      # the benches of each house
	for q: Dictionary in Village.seats: if q.has("y"): for l: Dictionary in _round_it(by, q): seats.get_or_add(Vector2(l.x, l.z), []).append(q)
	for o: Dictionary in Village.fires: if o.high > 0.2 and not o.get("forge") and _is_of(p, o): L.append(_by_hearth.bind(v, o, by, seats))
	for q in v.who: if not q.post and not q.more.has("beat"): L.append(_his_bed.bind(v, q, lots))      # at a post he stands by night too: the bed is somebody else's
	L.append(_for_a_guest.bind(v, lots))
	return L

## Where one stands of an evening by a door under a street's lantern.
static func _by_door(v: Place, o: Dictionary, way: float) -> void:
	var side := Vector2(1.5, 1.7).rotated(-way)
	var on := Vector2(1.5, 6.0).rotated(-way)
	var k := v.net.near(o.door.x + side.x, o.door.z + side.y, 1.6)
	if k < 0: return
	var s := _here(v.net.place(k).x, v.net.place(k).y, 0.0)
	s.yaw = atan2(o.door.x + on.x - s.x, o.door.z + on.y - s.z)
	if _lantern_near(s): v.eve.append(s)

## Who sits by a hearth: on the benches of the house, or on stools round it.
static func _by_hearth(v: Place, o: Dictionary, by: Dictionary, seats: Dictionary) -> void:
	var there := 0
	for l: Dictionary in _round_it(by, o):
		var own: Array = seats.get(Vector2(l.x, l.z), [])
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
	if there > 0: return
	for s in _ring(v, o, 7, 1.35, o.x):
		var y := Things.slab_at(s.x, s.z, o.y + 0.2)
		if not is_finite(y): continue      # no floor there: beyond the wall of a narrow house
		there += 1
		if there > 4: break
		Things.put("stool", s.x - sin(s.yaw) * 0.12, s.z - cos(s.yaw) * 0.12, {"y": y, "ry": s.yaw})
		for l: Dictionary in _round_it(by, {"x": s.x, "z": s.z}): s.home = l
		v.home.append(s)

## One bed of every village is kept for a guest: where all are taken, a grown one who has his alone lies with another, or on a hide.
static func _for_a_guest(v: Place, lots: Array) -> void:
	var some := false
	for o: Dictionary in lots:
		var b := _bed_in(v, o)
		if b and b.bed in Village.beds: return
		some = some or _beds_in(o) > 0
	if not some: return
	for i in range(v.who.size() - 1, -1, -1):
		var q: Soul = v.who[i]
		if q.bed == null or not q.bed.bed in Village.beds or q.role == "elder" or q.more.has("child") or q.more.has("wed") or q.e.young.size(): continue
		var had := q.bed
		q.bed = null      # (neither is to find his own)
		var to := _share(v, q, true)
		if to == null: to = _hide_down(v, q)
		q.bed = to if to else had
		if to: return
	for q in v.who:      # two in every bed: two grown men, or women, who share one lie by the hearth
		var L := v.who.filter(func(w: Soul) -> bool: return q.bed != null and q.bed.bed.has("of") and w.bed != null and is_same(w.bed.bed.get("of"), q.bed.bed.of))
		if L.size() != 2 or L.any(func(w: Soul) -> bool: return w.role == "elder" or w.more.has("child") or w.more.has("wed")): continue
		var had := [L[0].bed, L[1].bed]
		for w: Soul in L:
			w.bed = null
			w.bed = _hide_down(v, w, true)
		if L[0].bed and L[1].bed: return
		for i in 2: L[i].bed = had[i]

## Who lies in one of a village's beds just now, or null.
static func sleeper(b: Dictionary) -> Soul:
	for v in _places:
		if not v.laid or Vector2(v.p.focus[0] - b.x, v.p.focus[1] - b.z).length() > 400.0: continue
		for q in v.who: if q.st == "stay" and q.spot and q.spot.bed != null and is_same(q.spot.bed.get("of", q.spot.bed), b): return q
	return null

static func _his_bed(v: Place, q: Soul, lots: Array) -> void:
	var small: bool = q.more.get("child", 99) < 8
	if q.more.has("wed") or small: q.bed = _share(v, q)
	if q.home != null and q.bed == null: q.bed = _bed_in(v, q.home)
	if q.bed == null: q.bed = _share(v, q)
	if q.bed == null and not q.more.has("child"): q.bed = _share(v, q, true)
	if q.bed == null: q.bed = _hide_down(v, q)
	if q.bed != null or q.home == null: return
	for with_others: bool in [false, true]:      # his house cannot be walked into (its doors look at a bank, in a town on a hill): he moves to one that stands empty, else to somebody who has a bed to spare
		for o: Dictionary in lots:
			if o.get("only") or not with_others and v.who.any(func(w): return w != q and _same(w.home, o)): continue
			q.bed = _bed_in(v, o)
			if q.bed:
				q.home = o
				return

## Two in a wide bed, as people slept: man and wife, a child with its parents; two grown of a kind (`any`) where there are more people than beds. Each lies a hand's breadth to his own side of the middle.
const APART := 0.24      # (at 0.31 their elbows came out through the side of the bed)

static func _share(v: Place, q: Soul, any := false) -> Spot:
	for w in v.who:
		if w == q or w.bed == null or w.bed.bed.has("of") or w.bed.bed.get("hide"): continue
		if not (any and _same(w.home, q.home) and w.woman == q.woman and not w.more.has("child") and not w.more.has("wed") or w.n == q.more.get("wed", "") or w.more.get("wed", "") == q.n or q.more.has("child") and w.e in q.e.kin): continue
		var b: Dictionary = w.bed.bed
		var its := Bedclothes.bunk(b)
		if its and its.other >= 0:      # there it has two places already
			if v.who.any(func(o: Soul) -> bool: return o.bed != null and is_same(o.bed.bed, Village.beds[its.other])): continue
			var at := _here(w.bed.x, w.bed.z, w.bed.yaw)
			at.bed = Village.beds[its.other]
			return at
		var side := Vector2(cos(b.a), -sin(b.a)) * APART
		var two: Array[Spot] = []
		for k: float in [-1.0, 1.0]:
			var s := _here(w.bed.x, w.bed.z, w.bed.yaw)
			s.bed = {"x": b.x + side.x * k, "z": b.z + side.y * k, "y": b.y, "a": b.a, "of": b, "made": Bedclothes.made(b)}
			if b.has("h"): s.bed.h = b.h
			two.append(s)
		w.bed = two[0]
		return two[1]
	return null

## A free bed of that house one can come to.
static func _bed_in(v: Place, o: Dictionary) -> Spot:
	var box := _under(o)
	for i in range(floori(box.position.x / 16.0), floori(box.end.x / 16.0) + 1):
		for j in range(floori(box.position.y / 16.0), floori(box.end.y / 16.0) + 1):
			for b: Dictionary in _beds.get(Vector2i(i, j), []):
				var s := _lie_in(v, b) if _in(o, b) else null
				if s: return s
	return null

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
	if v.who.any(func(w): return w.bed != null and is_same(w.bed.bed.get("of", w.bed.bed), b)): return null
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
static func _hide_down(v: Place, q: Soul, close := false) -> Spot:      # close: with an arm's length between them, where there is little room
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
			if v.who.any(func(w): return w.bed != null and (_side_by_side(w.bed.bed, x, z, a) < 0.85 if close else Vector2(w.bed.x - x, w.bed.z - z).length() < 2.2)): continue
			var y := Things.slab_at(x, z, Land.height(x, z) + 0.6)
			if Houses.room_at(x, z) == null: continue
			Things.put("iHide_2", x, z, {"y": y + 0.02, "ry": a})
			var o := Spot.new()
			o.x = x + along.x * 0.9
			o.z = z + along.y * 0.9
			o.yaw = a
			o.home = s.home
			o.bed = {"x": x, "z": z, "y": y - 0.42, "a": a, "hide": true}
			return o
	return null

## How far two who lie are from each other at the nearest.
static func _side_by_side(b: Dictionary, x: float, z: float, a: float) -> float:
	var m := Vector2(b.x, b.z)
	var u := Vector2(sin(b.a), cos(b.a)) * 0.95
	var o := Vector2(sin(a), cos(a)) * 0.95
	var L := Geometry2D.get_closest_points_between_segments(m - u, m + u, Vector2(x, z) - o, Vector2(x, z) + o)
	return L[0].distance_to(L[1])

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
	var F := L.filter(func(s): return s.by == null and not q.v.who.any(func(w): return w != q and w.spot == s) and _room(q, s.x, s.z, null, 0.45))
	var wide := F.filter(func(s): return _room(q, s.x, s.z, null, 0.7))      # not close up to another while there is room elsewhere
	return wide.pick_random() if wide else F.pick_random() if F else null

static func _hearth(q: Soul) -> Spot:
	var s := _any(q, q.v.home.filter(func(o): return _same(o.home, q.home)))
	return s if s else _any(q, q.v.home.filter(func(o): return not _anothers(q, o.home)))

## Whether two are one house. By where they stand: a house of several rooms is written down once for each, and these are not the same thing to the machine (Old Aslak sat by another's hearth for it, a hundred metres off).
static func _same(a: Variant, b: Variant) -> bool: return a != null and b != null and a.x == b.x and a.z == b.z

## A house kept for one man alone: nobody else sits down in it.
static func _anothers(q: Soul, l: Variant) -> bool: return l != null and l.get("only") and not _same(l, q.home)

## The next thing for him to do. What goes before all else first: a post, the feast after a rite, Old Aslak's yard, his guests of an evening; then the errands; at night his bed. mid: his village wakes, and he is in the middle of something.
static func _pick(q: Soul, mid := false) -> Spot:
	var v := q.v
	var s: Spot = null
	if q.post: s = q.post
	elif q.more.has("beat"): s = _here(q.more.beat[0][0], q.more.beat[0][1], q.more.beat[0][2])
	elif v.ground == null: s = q.at
	elif _feasts(q): s = _or(_any(q, v.fire), _hearth(q))
	elif q.n == AslaksYard.HIS and Waters.at_home(): s = AslaksYard.picks(_phase(_way_home(q)), _wet())
	elif q.at and q.more.has("late") and _phase() == "eve": s = q.at      # who has guests of an evening
	if s or v.ground == null:
		_off(q)
		return s
	_now(v)
	if q.more.has("fair") and not mid:
		s = Fair.sends(q)
		if s:
			_off(q)
			return s
	q.e.x = q.x
	q.e.z = q.z
	s = Errand.midway(v.ground, q.e) if mid else Errand.next(v.ground, q.e)
	if s: return s
	return _or(q.bed if Errand.asleep(v.ground, q.e) else null, _or(_hearth(q), _any(q, v.fire)))

## What the runner is told of the hour, the weather and the hero.
static func _now(v: Place) -> void:
	var g := v.ground
	g.hour = Play.S.day.t
	g.day = int(Play.S.day.n)
	g.season = Sky3.season
	g.wet = _wet()
	g.storm = g.wet and Sky3.now.rain > 0.9
	g.him = _him
	g.look = Vector2(_ahead.x, _ahead.z).normalized()

## He leaves what he was about.
static func _off(q: Soul) -> void:
	if q.e == null or q.e.act == "" or q.v.ground == null: return
	Errand.drop(q.v.ground, q.e)
	q.load = ""

## He is where his step is done.
static func _there(q: Soul) -> void:
	if q.spot and q.spot.is_ == "goes_over": return Fair.comes(q)
	if q.e == null or q.e.act == "": return _take(q, q.spot.tool if q.spot else "")
	q.e.x = q.x
	q.e.z = q.z
	q.e.yaw = q.spot.yaw
	Errand.arrives(q.v.ground, q.e)
	q.t = q.e.stay
	_take(q, Acts.held(q.e.does, q.e.tool))
	q.lay_up = q.spot.high - 0.45 * (q.tall if q.tall < 0.85 else 1.0) if q.spot.sit else 0.0

## His village wakes, or he comes back into it: he is in the middle of something, and every other one of them just now on his way to the next.
static func _wakes(q: Soul) -> void:
	_stand_at(q, _pick(q, true))
	if q.e.act and randf() < 0.5: q.t = randf() * 1.5

static func _or(a: Spot, b: Spot) -> Spot: return a if a else b

static func _stand_at(q: Soul, s: Spot) -> void:
	q.spot = s
	q.path = PackedVector2Array()
	q.st = "stay"
	q.t = 4.0 + randf() * 16.0
	q.load = ""
	if q.e and q.e.act and q.e.place != s: _off(q)
	if s:
		q.x = s.x
		q.z = s.z
		q.yaw = s.yaw
		_there(q)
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
	var errand := q.e != null and q.e.act != ""
	if s == null: return
	if q.v.net == null: return _stand_at(q, s)
	q.path = q.v.net.path(out, _before(q.v, s))
	q.pi = 0 if out.distance_to(from) > 0.3 else 1
	if q.path.size():
		var last := q.path.size() - 1
		if (s.sit or s.from != Vector2.INF) and last > 0: q.path.append(Vector2(s.x, s.z))
		else: q.path[last] = Vector2(s.x, s.z)
	if q.path.size() == 1 and from.distance_to(Vector2(s.x, s.z)) > 0.3:      # a step or two to the bench beside him is walked as well
		q.path = PackedVector2Array([from, Vector2(s.x, s.z)])
		q.pi = 1
	q.st = "walk" if q.path.size() > 1 else "stay"
	_take(q, "")
	q.load = Acts.carries(q.e.load if q.e.load else q.e.hold) if errand and q.st == "walk" else ""
	if q.path.is_empty():
		if q.d < 90.0 and s.bed == null:      # no way there: he does not leap to it before his eyes, but thinks of something else
			if errand: Errand.no_way(q.v.ground, q.e)
			q.spot = _here(q.x, q.z, q.yaw)
			q.t = 1.0 + randf() * 3.0
		else: _stand_at(q, s)
	elif q.st == "stay": _there(q)

## Where he stands before he sits down there, and when he has got up: the nearest free square to a bench against a wall may lie beyond the wall.
static func _before(v: Place, s: Spot) -> Vector2:
	if s.from != Vector2.INF: return s.from
	if not s.sit or v.net == null: return Vector2(s.x, s.z)
	var k := v.net.near(s.x + sin(s.yaw) * 0.6, s.z + cos(s.yaw) * 0.6, 0.9)
	return v.net.place(k) if k >= 0 else Vector2(s.x, s.z)

static func _take(q: Soul, tool: String) -> void:
	if q.tool == tool: return
	q.tool = tool
	if not Rite.bears(q): q.fig.hold("R", tool if tool else null)

# ---------------------------------------------------------------- each frame

static var _eye := Vector3.ZERO
static var _him := Vector2.INF
static var _ahead := Vector3.FORWARD

static func tick(dt: float, h: Hero) -> void:
	if it == null or dt <= 0.0: return
	Watch.tick()
	Traces.tick(dt)
	_eye = Main.it.cam.global_position
	_him = Vector2(h.p.x, h.p.z)
	_ahead = -Main.it.cam.global_basis.z
	_turned = false
	_throng = _near
	Man.cloaks = 10.5 if _throng > 8 else Man.CLOAK
	_near = 0
	_clock += dt
	var ph := _phase() + (" wet" if _wet() else "")
	var change := ph != _was and _was != ""
	_was = ph
	var turns := _wet() != _was_wet
	_was_wet = _wet()
	_scare_t -= dt
	var looks := _scare_t < 0.0
	if looks:
		_scare_t = 0.4
		_scare = _frightens()
	var woke := false
	for v in _places:
		var far := Vector2(h.p.x - v.p.focus[0], h.p.z - v.p.focus[1]).length()
		if far > AWAKE:
			if v.on: _sleep(v)
			continue
		if not v.laid:
			if v.jobs: _lay_on(v)
			elif v.task < 0:
				if not woke: _wake(v)      # one quarter of a town a frame
				woke = true
			elif WorkerThreadPool.is_task_completed(v.task):
				WorkerThreadPool.wait_for_task_completion(v.task)
				v.task = -1
				v.jobs = _woken(v)
			if not v.laid: continue
		if not v.on:
			v.on = true
			for q in v.who:
				if q.stale: _wakes(q)
				q.stale = false
		if turns and v.ground: _now(v)
		for q in v.who:
			if q.post: _off(q)      # who has been set at a post stays there (a torch went out of a hand for a frame in the rite, when the weather turned)
			elif q.e.act == "": if change: q.t = randf() * 9.0
			elif turns and q.st == "stay" and not Errand.turns(v.ground, q.e): q.t = minf(q.t, randf() * 5.0)
			if looks and q.more.has("child"): _runs_in(q)
			_one(q, dt, h)
	Fair.tick(dt)
	Murmurs.tick(dt)

## The children of a village run in when he comes near with a blade in his hand, or with something after him, and stay there till it is put away (an axe or a knife is a tool: everybody carries one).
const FEARS := 11.0
static var _scare := false
static var _scare_t := 0.0

static func _frightens() -> bool:
	if Fight.hunted(): return true
	return Raid.blade() and not Play.ITEM[Play.S.slots[int(Play.S.hand)].it].get("hand", "") in ["axe", "knife"]

static func _runs_in(q: Soul) -> void:
	if not _scare or q.v.ground == null or q.e.act == "home" or q.st == "stay" and q.spot != null and q.spot.bed != null: return
	if q.e.act == "in":
		if q.d < 45.0 and q.st == "stay": q.t = maxf(q.t, 5.0)
		return
	if q.d > FEARS or q.home != null and Houses.room_at(q.x, q.z) != null: return
	_off(q)
	_now(q.v)
	q.e.x = q.x
	q.e.z = q.z
	var s := Errand._begin(q.v.ground, q.e, "in")
	if s: _go(q, s)

static func _sleep(v: Place) -> void:
	v.on = false
	for q in v.who:
		q.fig.visible = false
		if q.more.has("angle"): _rod(q)
		q.d = 1e9
		q.solid[1] = -9999.0
		q.stale = true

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
	var g := WaysideSets.level(q.x, q.z)      # the ground, or a lake's ice in winter
	var from := q.y + 0.2 if q.y else g + 0.8
	return maxf(g, Things.slab_at(q.x, q.z, from if g > 0.0 else maxf(from, 2.0)))      # over water he stands on the jetty, never on the bottom under it (Palne on the Long Quay, as the town woke)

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
		if q.st == "walk": want = atan2(q.aims.x - q.x, q.aims.y - q.z)
		if q.held > 0.0 and q.held < 2.2: want = atan2(dx, dz)
	else:
		q.t -= dt
		var s := q.spot
		if s: want = s.yaw
		if q.talk:
			if not q.sits: want = atan2(dx, dz)
			if q.d > 5.0: q.talk = 0
		elif q.d < 3.4 and not Ch1.riting() and s and not s.sit and s.bed == null and _does(q) == "" and s.clip == "" and q.mate == null: want = atan2(dx, dz)
		if q.t < 0.0 and s and s.bed != null and _phase() == "night": q.t = 12.0
		if q.e.now >= 0.0:
			q.t = q.e.now
			q.e.now = -1.0
		if q.t < 0.0 and Errand.waits(q.e): q.t = 1.0
		if q.t < 0.0 and not q.talk and not _turned:
			_turned = true
			_go(q, _pick(q))
	if q.hood != _was_wet and q.d < SEEN and randf() < dt * 0.5: _hood(q)
	if q.st == "walk" or q.spot == null or not q.spot.sit: q.eats = _feasts(q) and q.i % 3 != 1
	q.sits = q.st == "stay" and q.spot != null and q.spot.sit and not (q.eats and _feasts(q))
	# he who eats on his feet stands before the log, not in it
	if q.st == "stay" and q.spot != null and q.spot.sit:
		var fore := move_toward(q.fore, 0.0 if q.sits else 0.42, dt * 0.9)
		q.x = q.spot.x + sin(q.spot.yaw) * fore
		q.z = q.spot.z + cos(q.spot.yaw) * fore
		q.fore = fore
	elif q.tall < 0.85 and q.st == "stay" and q.spot != null and DoingsOf.PLACE.has(_does(q)) and not _does(q) in ["feed_fire", "poke_fire", "stir", "stir_low", "warm"]:      # a child's arms are short: a step nearer, but never to a fire
		q.fore = move_toward(q.fore, float(DoingsOf.PLACE[_does(q)][1][2]) * (1.0 - q.tall), dt * 0.9)
		q.x = q.spot.x + sin(q.spot.yaw) * q.fore
		q.z = q.spot.z + cos(q.spot.yaw) * q.fore
	else: q.fore = 0.0
	if q.st == "stay" and q.spot != null and not q.spot.sit and q.spot.bed == null and q.post == null and q.d < 60.0 and (q.e.act == "" and q.spot.role == "" or q.e.act in ["word", "stroll", "lantern"]): _off_the_wall(q, dt)      # stopped for a word in a doorway: not in the post
	q.yaw += wrapf(want - q.yaw, -PI, PI) * (1.0 - exp(-(7.0 if q.st == "walk" else 4.0) * dt))
	if q.due == 0.0 or goes > 0.0 and q.d < 18.0: q.level = _floor(q)      # further off as often as he is drawn
	var at := q.level + (q.lay_up if q.sits else 0.0)
	q.y = at if absf(q.y - at) > 1.5 else at + (q.y - at) * exp(-12.0 * dt)
	q.speed = goes + (q.speed - goes) * exp(-10.0 * dt)
	var lies := q.st == "stay" and q.spot != null and q.spot.bed != null
	q.solid[0] = q.x
	q.solid[1] = q.z if q.d < 30.0 and not lies else -9999.0
	q.solid[3] = q.y + 1.8 * q.tall
	q.solid[4] = q.y - 0.5
	_show(q, dt, h, lies)

## It rains: whoever goes out in it draws a hood up, and lets it down again under a roof. (Every fourth does not mind; the north's people and the watch have theirs on as it is.)
static func _hood(q: Soul) -> void:
	var f := q.fig
	var head := ""
	for n: String in f.parts: if n.begins_with("head_") and n.ends_with("_hair"): head = n.trim_suffix("_hair")      # whichever head: since each has a face of his own nobody in Brynjasmark drew a hood
	if head == "" or q.i % 4 == 3 or f.parts.has("ironCap") or f.held.has("head"):      # (a cap or a head cloth will do)
		q.hood = _was_wet
		return
	if _was_wet and (q.sits or Houses.room_at(q.x, q.z) != null): return      # when he steps out
	q.hood = _was_wet
	hooded(f, q.hood, ["walnut", "moss", "slate", "woad", "soot"][q.i % 5])

## His hood drawn up, or down and out of sight, and his hair with it.
static func hooded(f: Fig, up: bool, dye := "walnut") -> void:
	var head := ""
	for n: String in f.parts: if n.begins_with("head_") and n.ends_with("_hair"): head = n.trim_suffix("_hair")
	var on := Garb.up(f.parts.keys())
	if up and not f.parts.has(on[0]):
		for n: String in on: f.put_on(n)
		f.tint(on[0], Garb.colour(dye).darkened(0.12))
		Garb.room(f)
	for n: String in on: if f.parts.has(n): f.parts[n].visible = up
	if f.parts.has(head + "_hair"): f.parts[head + "_hair"].visible = not up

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
	var s := q.pace * (q.e.gait if q.e else 1.0)
	if q.e and q.e.runs: s = RUNS
	if _was_wet and q.spot and q.post == null and q.role != "elder" and not q.load in ["yoke", "bucket"]: s = maxf(s, 2.6 if not q.spot.open or q.spot.home != null else 1.9)      # in out of the rain; and nobody takes his time in it
	q.aims = _aim(q)
	var want := atan2(q.aims.x - q.x, q.aims.y - q.z)
	var ahead := q.d < 1.25 and absf(wrapf(to_him - want, -PI, PI)) < 0.8
	q.held = q.held + dt if ahead else 0.0
	if ahead and q.held < 2.2: return 0.0
	if absf(wrapf(want - q.yaw, -PI, PI)) > 1.1: s *= 0.35
	var l := q.path[q.pi].distance_to(Vector2(q.x, q.z))
	var m := minf(l, s * dt)
	if l > 1e-4:
		var u := Vector2(q.x, q.z).direction_to(q.aims)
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
			_there(q)
		else: q.aims = _aim(q)
	return m / maxf(dt, 1e-4)

## Somebody is in his way: he goes by on the right of him.
static func _give_way(q: Soul, dt: float) -> void:
	q.by_t = move_toward(q.by_t, -12.0, dt)
	q.alone -= dt
	if q.alone > 0.0: return
	var near := 30.0
	for o in q.v.who:
		var apart := maxf(absf(o.x - q.x), absf(o.z - q.z))
		if apart > 3.4:
			near = minf(near, apart)
			continue
		if o != q: near = 0.0
		if o != q and q.by_t < -5.0 and (o != q.by or q.by_t < -11.0) and o.st == "walk" and absf(o.x - q.x) < 3.4 and absf(o.z - q.z) < 3.4 and absf(o.y - q.y) < 1.0 and absf(wrapf(atan2(o.x - q.x, o.z - q.z) - q.yaw, -PI, PI)) < 0.7 and absf(wrapf(o.yaw - q.yaw, -PI, PI)) > 2.0:
			for w: Array in [[q, o], [o, q]]:      # two who meet: a look and a nod, and both walk on
				w[0].by = w[1]
				w[0].by_t = PASS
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
	q.alone = (near - 3.4) / (2.0 * RUNS)      # both at a run, the one toward the other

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
## So near his feet are set on the ground, his hair swings and he looks about him; further off, when he only walks, sits or stands, his movements alone will do (a third of what he costs). Whoever is at
## something is whole to 38 m, or he would stand there with his tool held still, and at the wide movements to 70.
const WHOLE := 24.0

## So many seconds from one pose to the next for one who sits, stands or is at something slow, from 14 m off. His hands go at a few metres a second in a second at the most: between two such poses
## they are a tenth or two of a pixel off their way at 3440 by 1440 (Glide.SLOW allows a third). A walk and a wide blow keep the pace of Glide.every.
static var slowly := 0.06      ## (a test sets it otherwise: bot=far_walk slowly=0)

static func _show(q: Soul, dt: float, h: Hero, lies: bool) -> void:
	q.fig.visible = q.d < SEEN
	if not q.fig.visible:
		if q.more.has("angle"): _rod(q)
		return
	q.due += dt
	if q.d < 18.0: _near += 1
	var at := Vector3(q.x, q.y, q.z)
	var m := Man.of(q.fig)
	if q.due + dt * 0.5 < q.every and lies == q.lay and (not q.out or _unseen(q)):
		m.glide(dt, at, q.yaw)
		return
	var out := _unseen(q)
	var off := Glide.far(q.fig, at)
	var want := 0.12 if out else Glide.every(off) * q.turn
	if q.st == "stay" and q.speed < 0.1 and not q.e.does in Acts.WIDE: want = maxf(want, slowly * smoothstep(5.0, 14.0, off))
	if _throng > 8 and q.d > 6.0: want = maxf(want, 0.015)      # Skuggaby's market with everybody out
	q.every = want if out or q.out else Glide.eased(q.every, want, q.due)
	q.out = out
	q.lay = lies
	m.paces(0.0 if out else q.every, dt, at, q.yaw)
	if lies: _in_bed(q)
	else:
		Bedclothes.off(q.fig)
		if q.fully: off *= 0.93
		var does := _does(q) if q.st == "stay" and off > WHOLE else ""
		q.fully = off < (WHOLE if does == "" else 70.0 if does in Acts.WIDE else Man.NEAR)
		var o := _asked(q, h, q.fully)
		if q.more.has("rod"): (q.more.rod as Fisher).tick(q.due, o)      # he sits and fishes (Gamli: src/gamli.gd)
		if q.more.has("angle") or q.st == "stay" and q.spot and q.spot.more.has("to"): _rod(q, o)
		Man.worker(q, q.due, h, o)
	q.due = 0.0

static func _in_bed(q: Soul) -> void:
	var b: Dictionary = q.spot.bed
	var m := Man.of(q.fig)
	m.ask()
	m.empties()
	var lies := Bedclothes.place(b, b.a, float(b.get("h", 0.55)), q.tall)
	m.p = lies.p
	m.yaw = b.a
	m.tilt = lies.tilt
	m.clip = "lie"
	m.reach_r = lies.R
	m.reach_l = lies.L
	m.rate = 0.5
	m.rigid = true
	m.tick(q.due)
	Bedclothes.over(q.fig, b, q.due, lies.made)

## What Man is told of him: what he is at, whom he looks at. Him who speaks with him, the one he stands and talks with, and whoever comes near, a while at a time.
static func _asked(q: Soul, h: Hero, near: bool) -> Dictionary:
	var s := q.spot if q.st == "stay" else null
	var him := h.p + Vector3(0, 1.62, 0)
	var o := {"v": q.speed, "far": not near, "sit": q.sits, "rate": 0.35, "load": "torch" if Watch.burns(q) else q.load, "held": q.held > 0.0}
	var level := q.level
	if q.x > Land.UNDER: o.floor = Cave.stands
	elif absf(level - Land.height(q.x, q.z)) > 0.03: o.floor = func(_x: float, _z: float) -> float: return level
	var does := _does(q)
	var eats: bool = s != null and s.sit and not q.sits      # after a rite; at the meals of an ordinary day they eat by "eat_bowl", with a bowl and a spoon of its own
	var bowl := eats and q.d < 60.0
	if bowl != q.bowl:
		q.bowl = bowl
		Supper.bowl(q.fig, bowl)
	if s and not q.talk:
		o.work = does
		o.up = s.up
		if q.tall < 0.85 and DoingsOf.PLACE.has(does): o.up = minf(0.5, (float(DoingsOf.PLACE[does][2]) + s.up) / q.tall - float(DoingsOf.PLACE[does][2]))      # as high as the thing is, for one who is small
		if does == "bellows" and s.thing: o.use = _no_bellows()
		if q.e.act: o.what = Acts.lays(q.e.what)
		if s.clip: o.clip = s.clip
		elif q.e.act and q.e.does in Acts.CLIP: o.clip = q.e.does
		if eats:
			o.clip = "eat"
			o.rate = 0.7
		if does == "split" and q.d < 40.0: o.hit = func() -> void:
			Bits.burst("chip", Vector3(q.x + sin(q.yaw) * 0.85, q.y + 0.62, q.z + cos(q.yaw) * 0.85), 5)
			if q.d < 26.0: Snd.at("chop", Vector3(q.x, q.y + 0.6, q.z), 0.35)
		if q.n == AslaksYard.HIS and s.work == "knock" and q.d < 60.0: o.hit = AslaksYard.strikes.bind(q)
	elif s == null and does: o.work = does
	var mate: Soul = q.e.mate.who if q.e.mate else null
	q.mate = mate
	if q.talk:
		o.who = him
		o.talk = "says"
	elif mate and mate.st == "stay" and q.st == "stay":
		if not does in Acts.GOES_ON: o.work = ""
		elif _go_together(does, mate.e.does): o.with = mate.fig
		o.who = Vector3(mate.x, mate.y + 1.62 * mate.tall, mate.z)
		var mine := Murmurs.who == q if Murmurs.between(q, mate) else int(_clock / 5.0) % 2 == (0 if q.i < mate.i else 1)
		o.talk = "says" if mine else "hears"
	else:
		q.eye -= q.due
		q.nod -= q.due
		var seen := q.d < 7.0 and absf(wrapf(atan2(h.p.x - q.x, h.p.z - q.z) - q.yaw, -PI, PI)) < 1.8
		var busy := s != null and does != ""
		if q.d > 25.0: q.greeted = false
		if seen:
			if q.eye < (-7.0 if busy else -3.5): q.eye = 2.2 + randf() * 2.0
			if q.eye > 0.0 or q.d < 3.4 and not busy: o.who = him
			if q.d < 4.2 and not q.greeted and not busy and not q.sits and q.st == "stay":
				q.greeted = true
				q.nod = q.fig.span("greet")
			if q.role in ["merchant", "salt", "trader"] and s and not busy and q.d < 5.0: o.talk = "says"
		var other := Murmurs.other(q)      # somebody says something to him across his work, or he to somebody
		if other and not o.has("who"): o.who = Vector3(other.x, other.y + (1.1 if other.sits else 1.62) * other.tall, other.z)
		if s and s.with_ and s.with_.by and not o.has("who"): o.who = _looks_at(s.with_.by)
		if does in ["listen", "clap"] and s:
			for w in q.v.who:
				if w != q and w.st == "stay" and w.e.does in ["tell", "lyre"] and absf(w.x - q.x) < 6.0 and absf(w.z - q.z) < 6.0:
					o.with = w.fig
					o.who = Vector3(w.x, w.y + (1.1 if w.sits else 1.62) * w.tall, w.z)
		if q.by_t > 0.0 and q.by and q.st == "walk" and not o.has("who"):
			o.who = Vector3(q.by.x, q.by.y + 1.62 * q.by.tall, q.by.z)
			o.asks = func(m: Man) -> void: m.nod = 0.24 * sin(PI * clampf((PASS - q.by_t) / 0.7, 0.0, 1.0))
		if q.nod > 0.0 and q.st == "stay" and not q.sits:
			o.clip = "greet"
			o.erase("talk")
	if q.v.i == 0: Rite.asks(q, o)
	return o

## Whether two doings are the halves of one (DoingsOf: `with`).
static func _go_together(a: String, b: String) -> bool: return a == "bargain" and b == a or DoingsOf.ALL.get(a, {}).get("with", "") == b or DoingsOf.ALL.get(b, {}).get("with", "") == a

## What a child beside somebody has his eyes on: the hands, and now and then the face.
static func _looks_at(e: Errand.One) -> Vector3:
	var w: Soul = e.who
	var face := fposmod(_clock / 7.0 + w.i * 0.37, 1.0) < 0.3
	return Vector3(w.x + (0.0 if face else sin(w.yaw) * 0.5), w.y + (1.62 if face else 0.95), w.z + (0.0 if face else cos(w.yaw) * 0.5))

## What he works at, as src/man.gd has it: his errand's, or what is done where he has been put.
static func _does(q: Soul) -> String:
	if q.e and q.e.act:
		if q.st != "stay": return "spin" if q.e.hold == "spindle" and q.speed < 1.25 else ""      # her hands go on with it as she walks
		if q.e.does in ["take_up", "set_down"] and Acts.lays(q.e.what) == "": return ""
		return Acts.plays(q.e.does)
	return q.spot.work if q.spot else ""

## For a hearth whose own shape has its bellows: the doing moves these, which nobody sees (Uses.own).
static var _bags: Node3D = null
static func _no_bellows() -> Node3D:
	if _bags == null or not is_instance_valid(_bags):
		_bags = Node3D.new()
		for n: String in ["base", "topR", "topL"]:
			var c := Node3D.new()
			c.name = n
			_bags.add_child(c)
		_bags.visible = false
		Main.it.add_child(_bags)
	return _bags

## What stands in a village that has places at it.
static func _things_of(v: Place) -> Array:
	var o := {}
	for s in v.spots: if s.thing: o[s.thing] = true
	return o.keys()

## A step is done and has left something.
static func _left(_v: Place, what: String, at: Spot, o: Errand.One) -> void: Traces.leave(what, at, o.who.y)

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
		if yaw != null: d -= 1.1 * smoothstep(0.95, 0.985, off)      # whom he looks straight at answers, whoever sits beside that one: Gorm with a quest answered for Old Aslak on the same log
		if q in asks: d -= 0.9 * smoothstep(0.70, 0.95, off)      # one with a mark comes first only when he faces that one: Bergljot at his side answered for Grima before him (Roy)
		elif q.st == "stay" and q.spot != null and q.spot == q.at: d -= 0.7 * smoothstep(0.70, 0.95, off)      # and who keeps the stall he looks at before a buyer beside him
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
	_off(q)
	if q.v.ground: q.v.ground.who.erase(q.e)
	q.v.who.erase(q)
	if had == q: had = null

static func put(n: String, x: float, z: float, yaw := 0.0) -> void:
	var q: Variant = by_name(n)
	if q == null: return
	q.post = _here(x, z, yaw)
	if q.v.laid: _stand_at(q, q.post)

## Set down in his bed, until release.
static func abed(q: Soul) -> void:
	if q.bed == null or not q.v.laid: return
	q.post = q.bed
	_stand_at(q, q.bed)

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

static func _feasts(q: Soul) -> bool: return _clock < _feast_till and q.v.i == _feast and not q.more.has("child")

static func release(place := 0) -> void:
	for q: Soul in of(place):
		if q.v.net == null: continue
		q.post = null
		q.t = randf() * 6.0
