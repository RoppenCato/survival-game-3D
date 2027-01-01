extends "res://tests/decor_test.gd"
## Rested (src/rested.gd): what gives it, each kind of decoration once, what it does, its card and its place on the glass, older saves; and which beds have a fire by them.
##   LIGHT=1 T=170 GODOT="--fixed-fps 60 --headless" sh tools/run.sh ground=build bot=rested_test most=160 [part=kinds,rooms,told,does,old,means,takes]
##   without ground=build: part=arnor (chapter 0, and every bed of the water that stands: [water=south|north])
##   pictures: W=3440 H=1440 T=170 GODOT="--fixed-fps 60" sh tools/run.sh ground=build bot=rested_test part=look out=C:/folder

func play() -> void:
	plan = load("res://tests/decor_plan.gd").new(self)
	for part: String in str(main.args.get("part", "kinds,rooms,told,does,old,means,takes")).split(","):
		say("== " + part)
		Decor.start()
		await call("_is_" + part)

## One of each kind within, where he looks for it (decor_plan.gd has the rest).
const IN := [["light", ["bowlW", 0, Vector3(0, 0, -1.4), Vector3(0, 1.75, -4)]], ["rug", ["mat", 0, Vector3(1.4, 0, 0.4), Vector3(1.2, 0, 2.6)]], ["hanging", ["weave", 0, Vector3(-2, 0, -1.4), Vector3(-2, 2.0, -4)]],
	["wall", ["hung", 0, Vector3(1.6, 0, -2.6), Vector3(4, 1.6, -2.75)]], ["shelf", ["shelfB", 0, Vector3(1.6, 0, 3), Vector3(4, 1.75, 3)]], ["beam", ["onions", 0, Vector3(-3, 0, 2.6), Vector3(-3, 2.75, 1)]],
	["bench", ["benchB", 0, Vector3(2, 0, -1.4), Vector3(2, 0.5, -4)]], ["flowers", ["tubA", 0, Vector3(1.5, 0, 0.4), Vector3(3.5, 0, 1.6)]], ["trophy", ["hung", 1, Vector3(-1.6, 0, 3), Vector3(-4, 1.5, 3)]]]
const OUT := [["boxA", 0, Vector3(3, 0, 7), Vector3(3, 0.8, 4)], ["lampW", 0, Vector3(1, 0, 6.5), Vector3(1.75, 1.75, 4)], ["pikeW", 0, Vector3(-7, 0, -2), Vector3(-4, 1.9, -2)], ["benchB", 0, Vector3(7, 0, 1), Vector3(4, 0.3, 1)],
	["rackW", 0, Vector3(7, 0, 1), Vector3(4, 1.75, 1)], ["tubB", 0, Vector3(-2, 0, 6.5), Vector3(-2.0, -0.25, 4.6)]]

var bed: Dictionary

func lodge(fire := true, which := "bed") -> void:
	Build.clear()
	_stand("flat", 0.25)
	plan.walls()
	for p: Build.Piece in Build.parts.duplicate(): if p.k == "table" or p.k == "chest": Build.take(p)
	put(which, -2.4, 0, -2.2)
	if fire: put("hearth", 0.0, 0, 0.2)
	for p in Build.parts: p.pop = 1.0
	await step(4)
	bed = Build.pieces.filter(func(q: Dictionary) -> bool: return q.k == which)[0]
	h().place(Vector3(bed.x + 1.2, bed.y, bed.z + 1.2), 0.0)
	await step(2)

func has() -> Array: return Rested.round_bed(bed).has

func _is_kinds() -> void:
	await lodge(false)
	want(not Rested.round_bed(bed).fire and Rested.sub(bed).begins_with("A fire"), "a bed without a fire: " + Rested.sub(bed))
	await lodge()
	want(Rested.round_bed(bed).fire and has().is_empty() and Rested.sub(bed) == "Rested for 12 minutes", "with one: " + Rested.sub(bed))
	for q: Array in OUT: plan.lay(q)
	want(has().is_empty(), "what hangs and stands outside is not in his room: %s" % [has()])
	var n := 0
	for q: Array in IN:
		if plan.lay(q[1]) == null: continue
		n += 1
		want(q[0] in has() and has().size() == n, "%s: %s, %s" % [q[1][0], Rested.WORDS[q[0]], Rested.sub(bed)])
	plan.lay(["rug", 0, Vector3(0, 0, -0.6), Vector3(0, 0, -2.3), PI / 2.0])
	plan.lay(["lampO", 0, Vector3(0, 0, 2.6), Vector3(0, 2.75, 1)])
	want(has().size() == 9 and Rested.long(has()) == 1800.0, "a second rug and a second light add nothing: " + Rested.sub(bed))
	var t := Time.get_ticks_usec()
	for i in 20: Rested._look(bed)
	say("   looked through once: %.1f ms, %d pieces" % [(Time.get_ticks_usec() - t) / 20000.0, Build.parts.size()])
	for w: String in Rested.lines(has()): say("   " + w)
	for w: String in Rested.lines(["light", "rug"]): say("   " + w)
	for p: Build.Piece in Build.parts.duplicate(): if p.k == "bed": Build.take(p)
	put("bedC", -2.4, 0, -2.2)
	bed = Build.pieces.filter(func(q: Dictionary) -> bool: return q.k == "bedC")[0]
	want("carved" in has() and Rested.long(has()) == 1920.0, "the carved bed is one thing more: " + Rested.sub(bed))

## A wall through the house, with a door and without; and a storey over it.
func _is_rooms() -> void:
	for door: bool in [true, false]:
		await lodge()
		for z: int in [-3, -1, 1, 3]: put("door" if door and z == 1 else "wall", 0.0, 0, z, PI / 2.0)
		await step(2)
		plan.lay(["shelfB", 0, Vector3(1.6, 0, 3), Vector3(4, 1.75, 3)])
		want(has() == (["shelf"] if door else []), "a shelf in the next room, %s: %s" % ["through a door" if door else "walled off", has()])
	await lodge()
	for x: int in [-3, -1]: for z: int in [-3, -1]: put("floor", x, W, z)
	await step(2)
	var n := Build.parts.size()
	put("rug", -2.0, W + 0.05, -2.0)
	want(Build.parts.size() == n + 1 and has().is_empty(), "a rug in the loft over him is not his room's: %s" % [has()])

## The first of a kind laid within reach of his bed is told of, once.
func _is_told() -> void:
	await lodge()
	hold("mat")
	await step(4)
	UI.noted = {}
	plan.lay(IN[1][1])
	await step(3)
	want(UI.noted.get("x") == "Rested lasts longer here: a rug", "the first rug: %s" % [UI.noted.get("x")])
	UI.noted = {}
	plan.lay(["rug", 0, Vector3(0, 0, -0.6), Vector3(0, 0, -2.3), PI / 2.0])
	await step(3)
	want(UI.noted.is_empty(), "nothing of the second")
	for p: Build.Piece in Build.parts.duplicate(): if p.k in ["rug", "mat"]: Build.take(p)
	await step(3)
	plan.lay(IN[1][1])
	await step(3)
	want(UI.noted.is_empty(), "nor when it is taken up and laid again")
	main.building(false)

func _is_does() -> void:
	await lodge()
	plan.lay(IN[1][1])
	Play.S.buffs = {}
	var most := [Play.max_hp(), Play.max_st()]
	h().place(Vector3(bed.x + 1.2, bed.y, bed.z + 1.2), 0.0)
	Rest.rest(bed, true)
	await secs(6.0)
	want(h().p.y - bed.y < 0.8, "in the bed, %.2f m over its foot" % (h().p.y - bed.y))
	want(not Play.S.buffs.has("rested") and Rest.card().get("still", false), "he lies there, and the card stands beside him")
	await secs(4.0)
	want(Play.S.buffs.has("rested") and absf(Play.S.buffs.rested.t - 840.0) < 5.0, "a while of rest: %s" % [Play.S.buffs])
	Rest.up()
	await secs(3.0)
	want(most == [Play.max_hp(), Play.max_st()], "no more health and no more breath of it")
	Rested.give(300.0)
	want(Play.S.buffs.rested.t > 800.0, "a poorer rest takes nothing from a better")
	# what it does, by the numbers
	for on: bool in [false, true]:
		Play.S.buffs = {}
		if on: Rested.give(720.0)
		Play.S.hp = 20.0
		Play.S.st = 0.0
		for i in 60:
			Play.hurt()      # he is in a fight all the while
			Play._breath(1.0 / 60.0, h())
		var st: float = Play.S.st
		for i in 240:
			Play.hurt()
			Play._breath(1.0 / 60.0, h())
		say("   %s: breath in a second %.1f, health in five seconds of a fight %.1f" % ["Rested" if on else "not", st, Play.S.hp - 20.0])
		want(absf(st - 24.0 * Garb.eased() * (1.3 if on else 1.0)) < 0.5 and absf(Play.S.hp - 20.0 - (3.0 if on else 0.0)) < 0.1, "as it is written")
	# the glass: three places, each its own, whichever are there
	Play.S.buffs = {}
	Rested.give(720.0)
	var alone: Vector2 = main.hud.buffs_at()[0][1]
	Meals.take("roastBoar")
	Meals.take("berryDrink")
	var L: Array = main.hud.buffs_at()
	want(L.map(func(q: Array) -> String: return q[0]) == ["food", "drink", "rested"] and L[2][1] == alone, "beside food and drink, in the same place without them: %s" % [L])
	var card: Dictionary = UiFacts.buff("rested")
	want(card.name == "Rested" and card.rows.size() == 3 and card.lines.size() > 0, "its card: %s %s" % [card.rows, card.lines.map(func(q: Array) -> String: return q[0])])

func _is_old() -> void:
	var S := {"buffs": {"bedC": {"hp": 20, "st": 30, "t": 900.0, "long": 1200.0}, "thorgunnaKeys": {"hp": 15, "st": 15, "t": 300.0}, "warmHall": {"hp": 10, "st": 20, "t": 100.0}}, "held": {}, "seen": {}}
	Meals.read(S)
	want(S.buffs.keys() == ["rested"] and S.buffs.rested.t == 900.0 and S.buffs.rested.mend == 3 and not S.buffs.rested.has("hp"), "an old save's bed, keys and seat are one: %s" % [S.buffs])
	Play.S.buffs = S.buffs
	want(UiFacts.buff("rested").rows.size() == 3, "and it has its card")
	want(UiFacts.buff("rested").lines.size() > 0, "with what there is yet")
	S = {"buffs": {"warmHall": {"hp": 10, "st": 20, "t": 100.0}}, "held": {}, "seen": {}}
	Meals.read(S)
	want(S.buffs.rested.at == "warmhall", "the seat by itself")

## Every kind can be made in chapter 1: some form of it of things home water gives.
func _is_means() -> void:
	const HOME_HAS := ["wood", "stone", "fiber", "leather", "flax", "flint", "berries", "fish", "boarMeat", "antler", "gudrunHead", "bearPelt", "bearHide", "wolfPelt"]
	for kind: String in Rested.KINDS:
		var L := []
		for tile: String in Decor.TILES:
			for e: Array in Decor.TILES[tile].of:
				if Rested.kind_of(e[0], e[1]) != kind or e[2] == Decor.SOIL: continue
				var c: Dictionary = Faces.cost(e[1]) if e[0] == "hung" else Build.KIND[e[0]].c
				if c.keys().all(func(k: String) -> bool: return k in HOME_HAS): L.append("%s %s" % [Decor.name_of(e[0], e[1]), c])
				else: say("   not at home: %s %s" % [Decor.name_of(e[0], e[1]), c])
		want(L.size() > 0, "%s: %s" % [Rested.WORDS[kind], ", ".join(L)])

## A camp: a shelter of boughs, a straw bed, a fire before it.
func _is_takes() -> void:
	Build.clear()
	_stand("flat", 0.0)
	put("leanTo", 0, 0, 0)
	put("bed", 0, 0, 0)
	put("hearth", 0, 0, 2.6)
	await step(3)
	say("   pieces: %s" % [Build.parts.map(func(p: Build.Piece) -> String: return p.k)])
	var L := Build.pieces.filter(func(q: Dictionary) -> bool: return q.k == "bed")
	if not want(L.size() == 1, "the bed finds room under the boughs"): return
	bed = L[0]
	want(Build.ceiling(bed.x, bed.z, bed.y) < 1e8 and Rested.round_bed(bed).fire, "a shelter with a fire before it is enough: " + Rested.sub(bed))

## Arnor's bed, and every bed there is in the water that stands.
func _is_arnor() -> void:
	for b: Dictionary in Things.beds:
		var d: Array = Play.fires().map(func(f: Dictionary) -> float: return Vector2(f.x - b.x, f.z - b.z).length())
		d.sort()
		if b.get("y") == null: b.y = Land.height(b.x, b.z)
		say("   a bed of the steading at %.0f, %.0f: %s, the nearest fires %s m" % [b.x, b.z, Rested.sub(b), d.slice(0, 2)])
	var n := 0
	for b: Dictionary in Village.beds: n += int(Rested.round_bed(b).fire)
	say("   %d of %d village beds have a fire in the house" % [n, Village.beds.size()])

func _is_look() -> void:
	await lodge()
	for q: Array in IN: if q[0] in ["light", "rug", "hanging", "bench", "trophy"]: plan.lay(q[1])
	Play.S.buffs = {}
	Meals.take("boarStew")
	Meals.take("angelicaBroth")
	main.building(false)
	h().place(Vector3(bed.x + 0.9, bed.y, bed.z + 1.3), 0.0)
	look(bed.x, bed.z)
	await secs(1.0)
	await pic("prompt", {"dist": 4.0, "pitch": 0.25})
	Rest.rest(bed, true)
	await secs(3.0)
	await pic("lies", {"dist": 4.6, "pitch": 0.45})
	await secs(7.0)
	await pic("given", {"dist": 4.6, "pitch": 0.45})
	Rest.up()
	await secs(4.0)
	await pic("hud", {"dist": 5.0, "pitch": 0.2})
	UI.open("bag")
	await secs(0.5)
	for q: Array in main.hud.buffs_at(): if q[0] == "rested": UI.at = q[1]
	for i in 8:
		UI.tick(1.0 / 30.0)
		await step()
	await pic("card", {"dist": 5.0, "pitch": 0.2})
	UI.shut()
	h().place(O + Vector3(1.0, 0, -0.4), 0.0)
	hold("mat")
	plan.lay(IN[4][1])
	look(O.x + 4, O.z + 3)
	await secs(0.3)
	await pic("laid", {"dist": 4.0, "pitch": 0.2})
	main.building(false)
