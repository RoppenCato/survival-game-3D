extends Bot
## What is worn since chapter 2:   sh tools/run.sh bot=wear_test [only=dress,numbers,helm,dye,cold,ears,men,make,saved] [out=C:/folder: pictures]
var only: PackedStringArray

func on(n: String) -> bool: return only.is_empty() or n in only

func play() -> void:
	only = String(main.args.get("only", "")).split(",", false)
	if not Arena.here: Arena.start()
	Arena.O.arms = ["plainSword"]
	Arena.O.wear = "leather"
	Arena.gear()
	UI.shut(true)
	await step(3)
	if on("dress"): await _dress()
	if on("numbers"): _numbers()
	if on("helm"): _helm()
	if on("dye"): await _dye()
	if on("cold"): _cold()
	if on("ears"): _ears()
	if on("men"): await _men()
	if on("make"): _make()
	if on("saved"): _saved()

func seen(n: String) -> bool: return h().fig.parts.has(n) and h().fig.parts[n].visible

## Everything put on out of the bag and taken off again; what is under it is not seen, and he is never without a body.
func _dress() -> void:
	for it: String in Garb.PIECE:
		var P: Dictionary = Garb.PIECE[it]
		var g: String = Play.ITEM[it].gear
		var was: Variant = Play.S.gear.get(g)
		Play.S.slots[7] = {"it": it, "n": 1}
		Play.use(7)
		await step(2)
		want(Play.S.gear[g] == it and P.on.all(seen), "%s is on him, and seen" % it)
		want((Play.S.slots[7] == null) == (was == null) and (was == null or Play.S.slots[7].it == was), "what he had there before is in the bag")
		if g == "tunic": want(not seen("tunic") and not seen("wolfTunic") and not seen("shirt") and not seen("wrap"), "no other coat under %s" % it)
		if g == "trousers": want(not seen("trousers") and not seen("legs"), "no other trousers")
		if g == "shoes": want(not seen("shoes") and not seen("feet"), "no other shoes")
		var body: Mesh = h().fig.parts.body.mesh
		want((body != h().fig.S.meshes.body) == P.has("helm"), "his hair is cut at the rim of a helm, and only then")
		want(seen("face") and seen("body"), "he has a head")
		for i in Play.SLOTS: if i > 0: Play.S.slots[i] = null
		Play.off(g)
		await step(1)
		want(not P.on.any(seen) and Play.S.gear[g] == null, "%s is off again" % it)
		for i in Play.SLOTS: if i > 0: Play.S.slots[i] = null
	for w: String in Arena.WEAR:
		Arena.O.wear = w
		Arena.gear()
		await secs(0.4)
		await pic("wear_" + w)

## Each step is worth having, none is more than the most there is, and the numbers on the board are those of the fight.
func _numbers() -> void:
	var last := -1.0
	for w: String in ["rags", "leather", "wolf", "padded", "mail", "long", "jarl"]:
		Arena.O.wear = w
		Arena.gear()
		var n := Garb.worn()
		say("   %s: armour %d, %d in 100 off, warmth %.1f" % [w, Garb.armour(), roundi(n * 100), Garb.warmth()])
		want(n > last and n < 0.72, "%s is better than what came before" % w)
		last = n
	want(UiBag.numbers_of_him().any(func(q: Array) -> bool: return q.size() > 2 and q[0] == "chest" and str(q[2]) == str(Garb.armour())), "his board tells the same number")

## A blow in ten slides off a helm; a light one does not stop him in troll hide.
func _helm() -> void:
	Arena.O.wear = "mail"
	Arena.O.shield = false
	Arena.gear()
	seed(5)
	var b := Beasts.make("axeman", h().p.x, h().p.z + 1.2, {"once": true, "dummy": true})
	var soft := 0
	for i in 400:
		Play.S.hp = 100.0
		h().one = {}
		h().dash = {}
		Fight.struck(20.0, b, {})
		if 100.0 - Play.S.hp < 20.0 * (1.0 - Garb.worn()) * 0.5: soft += 1
	want(soft > 22 and soft < 62, "%d of 400 blows slid off the helm" % soft)
	Arena.O.wear = "troll"
	Arena.gear()
	h().one = {}
	h().act("idle", {"track": "draw", "dur": 0.4})
	var one: Dictionary = h().one
	Play.S.gear.hood = null
	Fight.struck(14.0, b, {})
	want(h().one == one, "a light blow does not stop him in troll hide")
	Fight.struck(60.0, b, {"heavy": true})
	want(h().one != one, "a heavy one does")
	Play.S.hp = 100.0
	Beasts.gone(b)

func _dye() -> void:
	Arena.O.wear = "long"
	Arena.gear()
	Play.S.dye = {"mailCoat": "madder"}
	Play.wear()
	await step(1)
	want(h().fig.parts.mailCoat.get_instance_shader_parameter("tint") == Garb.colour("madder"), "red under his mail")
	Play.S.dye = {"mailCoat": "nonsense"}
	Play.wear()
	Play.S.dye = {}
	Play.wear()

func _cold() -> void:
	Arena.O.wear = "rags"
	Arena.gear()
	want(Garb.cold(10.0) == 10.0, "the cold bites all it can in rags")
	Arena.O.wear = "north"
	Arena.gear()
	want(Garb.cold(10.0) < 4.5, "furs keep most of it off: %.1f" % Garb.cold(10.0))

func _ears() -> void:
	Arena.O.wear = "mail"
	Arena.gear()
	want(Garb.clinks() > 1.0, "mail is heard further")
	Arena.O.wear = "padded"
	Arena.gear()
	want(Garb.clinks() == 1.0, "quilted linen is not")

func _men() -> void:
	for n: String in Garb.MEN:
		for i in 4:
			var o := Garb.look(n, i)
			var f := Fig.person(o)
			main.add_child(f)
			want(o.wear.all(func(k: String) -> bool: return f.parts.has(k)), "%s %d has all his clothes: %s" % [n, i, o.wear.filter(func(k: String) -> bool: return not f.parts.has(k))])
			f.free()
	for w: String in Garb.BY: for k: String in Garb.BY[w]:
		var o := Garb.of(k, 1, w)
		var f := Fig.person(o)
		main.add_child(f)
		want(f.held.size() == o.arms.size(), "a %s of the %s bears what he should: %s" % [k, w, f.held.keys()])
		f.free()
	want(Garb.of("axeman", 1, "home") == {}, "at home they are as they were")
	await step(1)

## Whatever is worn can be told of, seen in the bag, and what can be made is made of things that are.
func _make() -> void:
	for it: String in Garb.PIECE:
		want(ResourceLoader.exists("res://ui/icon/%s.png" % it), "%s has its picture" % it)
		want(UiFacts.of(it, false).size() > 0, "and its numbers")
	for r: Dictionary in Goods.RECIPES:
		want(Play.ITEM.has(r.it) and r.c.keys().all(func(k: String) -> bool: return Play.ITEM.has(k)), "%s is made of what there is" % r.it)

func _saved() -> void:
	Arena.O.wear = "jarl"
	Arena.gear()
	Play.S.dye = {"woolCloak": "moss"}
	var F: Dictionary = JSON.parse_string(JSON.stringify(Play.S))
	want(F.gear.tunic == "jarlCoat" and F.dye.woolCloak == "moss" and F.gear.hood == "jarlHelm", "a save keeps what he wears and its dye")
