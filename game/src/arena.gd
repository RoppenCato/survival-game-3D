class_name Arena
extends Node3D
## A place to try fights: a hazelled ring on open ground, as men went to for a duel, and whom he will to fight in it.
## From the command line (tools/run.sh): arena=wolf:4,farmer:1 arms=flintAxe,flintSpear,elmBow,torch wear=leather hard=fierce turns=2 [arena_at=x,z]
## From the start screen: "The arena" sets up a world of its own for it (Main.arena), and its board (src/ui/arena.gd) comes up: whom, with what, how hard. Nothing here is saved.

static var R := 11.0         ## how wide the ring is: a troll needs more room than men do (KIND.room)
const KINDS := [["farmer", "Farmer"], ["axeman", "Axeman"], ["spearman", "Spearman"], ["sword", "Swordsman"], ["archer", "Archer"], ["berserk", "Berserker"], ["captain", "Captain"], ["wolf", "Wolf"], ["boar", "Boar"], ["bear", "Bear"]]
## The trolls have a row of their own on the board. With them the ring is wider, and it is night: the day makes stones of them.
const TROLLS := [["brute", "The brute"], ["crawler", "The crawler"], ["jutul", "The lean one"], ["thurs", "Rime-thurs"], ["old", "The old one"], ["tussar", "The tussar"]]
const SETS := [["One man", {"axeman": 1}], ["Two farmers", {"farmer": 2}], ["Axe and spear", {"axeman": 1, "spearman": 1}], ["Two and a bow", {"sword": 1, "axeman": 1, "archer": 1}],
	["A ship's crew", {"captain": 1, "axeman": 2, "spearman": 1, "archer": 1}], ["The pack", {"wolf": 4}]]
const ROUNDS := [{"farmer": 1}, {"wolf": 2}, {"farmer": 2}, {"axeman": 1}, {"wolf": 3}, {"spearman": 1, "farmer": 1}, {"sword": 1}, {"axeman": 1, "archer": 1}, {"berserk": 1}, {"wolf": 4}, {"sword": 1, "spearman": 1, "farmer": 1}, {"bear": 1}, {"captain": 1, "axeman": 1, "archer": 1}]
const ARMS := ["woodSword", "ironSword", "plainSword", "waveSword", "jarlSword", "longSword", "shortSeax", "seax", "stoneAxe", "flintAxe", "copperAxe", "raidAxe", "beardedAxe", "daneAxe", "throwAxe", "stoneSpear", "flintSpear", "raidSpear", "broadSpear", "longSpear", "javelin",
	"cudgel", "ironMace", "morningStar", "maul", "bow", "elmBow", "hornBow", "crossbow", "torch"]
const WEAR := {"rags": {}, "leather": {"tunic": "tunic", "trousers": "trousers", "shoes": "shoes"}, "wolf": {"tunic": "wolfTunic", "trousers": "trousers", "shoes": "shoes", "hood": "wolfHood", "cloak": "wolfCloak"},
	"bear": {"tunic": "wolfTunic", "trousers": "trousers", "shoes": "shoes", "hood": "wolfHood", "cloak": "bearCape"},
	"padded": {"tunic": "paddedCoat", "trousers": "boundLegs", "shoes": "highBoots", "hood": "ironCap", "hands": "bracers"}, "plates": {"tunic": "lamellarCoat", "trousers": "boundLegs", "shoes": "highBoots", "hood": "woolHood", "hands": "bracers", "cloak": "woolCloak"},
	"mail": {"tunic": "mailShirt", "trousers": "boundLegs", "shoes": "highBoots", "hood": "nasalHelm", "hands": "bracers"}, "long": {"tunic": "mailCoat", "trousers": "boundLegs", "shoes": "highBoots", "hood": "spectacleHelm", "hands": "bracers", "cloak": "woolCloak"},
	"jarl": {"tunic": "jarlCoat", "trousers": "boundLegs", "shoes": "highBoots", "hood": "jarlHelm", "cloak": "jarlCloak"}, "north": {"tunic": "reindeerCoat", "trousers": "boundLegs", "shoes": "furBoots", "hood": "reindeerHood", "hands": "furGloves"},
	"troll": {"tunic": "trollCoat", "trousers": "boundLegs", "shoes": "furBoots", "hood": "crestedHelm", "hands": "bracers"}}
const HARD := {"still": {"dummy": true}, "mild": {"dm": 0.6, "wk": 1.7}, "game": {}, "fierce": {"dm": 1.35, "wk": 0.55}}

static var here := false
static var it: Arena
static var at := Vector3.ZERO
## What he picked: against whom, with what, in what (wear: one of WEAR, or "own": `on`), how hard; shield: true is the plain one; they: how the men are dressed (Garb.MEN), "" as their kind is.
static var O := {"who": {"axeman": 1}, "arms": ["ironSword", "flintSpear", "flintAxe", "elmBow", "cudgel", "torch"], "shield": true, "wear": "leather", "hard": "game", "turns": 2, "safe": false, "on": {}, "they": "", "arrows": "arrow", "runes": {"on": {}, "step": 0, "full": true}}
static var foes: Array[Foe] = []
static var there := ""           ## the water whose beasts these are ("": the one that stands)
static var st := "rest"          ## rest, fight, won
static var t := 0.0
static var round_ := 0
static var last := ""
static var _after := 0.0

## The arguments of the command line: arena=wolf:2,boar arms=... wear=... hard=... turns=...
static func from_args(a: Dictionary) -> void:
	O.who = {}
	for q: String in String(a.arena).split(",", false):
		var v := q.split(":")
		if Beasts.KIND.has(v[0]): O.who[v[0]] = int(v[1]) if v.size() > 1 else 1
	if a.has("arms"): O.arms = Array(String(a.arms).split(",", false))
	if a.has("wear"): O.wear = a.wear
	if a.has("hard"): O.hard = a.hard
	if a.has("turns"): O.turns = int(a.turns)
	if a.has("shield"): O.shield = a.shield != "0"
	if a.has("safe"): O.safe = true
	var spot: Variant = null
	if a.has("arena_at"):
		var v := String(a.arena_at).split(",")
		spot = Vector2(float(v[0]), float(v[1]))
	start(spot)
	if O.who: begin(O.who)

static func start(spot: Variant = null) -> void:
	here = true
	Play.keep = false      # the ring fills his bag as it likes: nothing of it is ever written over a saved game
	st = "rest"
	round_ = 0
	foes = []
	var q: Vector2 = spot if spot is Vector2 else _place()
	at = Vector3(q.x, Land.height(q.x, q.y), q.y)
	it = Arena.new()
	it.name = "Arena"
	Main.it.add_child(it)
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	_clear()
	it._ring()
	gear()
	_to_ring()

## The clearest and flattest round place of the starter island, away from the yard.
static func _place() -> Vector2:
	var best := Vector2(40, 0)
	var m := 1e9
	for i in 900:
		var a := i * 2.39996
		var r := 84.0 * sqrt((i + 0.5) / 900.0)
		var p := Vector2(cos(a), sin(a)) * r
		if Land.coast(p.x, p.y) < 14.0 or p.distance_to(Beasts.YARD_AT) < Beasts.YARD + 6.0: continue
		var y := Land.height(p.x, p.y)
		var q := 0.0
		for k in 8:
			for d: float in [5.0, R, R + 5.0]:
				var e := p + Vector2(cos(k * TAU / 8.0), sin(k * TAU / 8.0)) * d
				q += absf(Land.height(e.x, e.y) - y) * 1.4
				for w: Array in Things.near(e.x, e.y):
					if Vector2(w[0], w[1]).distance_to(p) < R + 5.0: q += 0.8      # nor a tree between him and the eye
		if q < m:
			m = q
			best = p
	return best

## What stands in the ring is taken out of it; the grass and the flowers stay.
static func _clear() -> void:
	for g in Things.kind_of.size():
		var p := Things.xf(g).origin
		if Vector2(p.x - at.x, p.z - at.z).length() > R + 0.8: continue
		var n: String = Things._list[Things.kind_of[g]].name
		if ["grass", "flower", "daisy", "clover", "tuft"].any(func(q: String) -> bool: return n.begins_with(q)): continue
		if Main.it.args.has("told"): print("out of the ring: ", n)
		Things.hide(Things.of_index(g))
	for g: Dictionary in Gather.around(at.x, at.z, R + 1.0):
		if Vector2(g.x - at.x, g.z - at.z).length() < R + 0.8: g.off = true

static func _to_ring() -> void:
	var h: Hero = Main.it.hero
	h.place(Vector3(at.x, Land.height(at.x, at.z + R - 2.5), at.z + R - 2.5), PI)
	Main.it.view.yaw = PI
	Main.it.view.pitch = 0.22
	Main.it.view.y = NAN

## What he has: the bar filled with what he picked, and what he wears.
static func gear() -> void:
	var S: Dictionary = Play.S
	S.slots.fill(null)
	for i in mini(6, O.arms.size()): S.slots[i] = {"it": O.arms[i], "n": {"throwAxe": 3, "javelin": 6}.get(O.arms[i], 1)}
	S.hand = 0 if O.arms else -1
	S.away = false
	S.gear = worn()
	S.arrows = 40
	S.flints = 40 if O.arrows == "flintArrow" else 0
	S.sheaf = {O.arrows: 40} if O.arrows in ["ironArrow", "bodkinArrow"] else {}
	S.lying = []      # what he threw in the last fight is in his hand again
	Fight.cocked = 1.0
	runes()
	Fight.let_go()
	Play.wear()
	UI.dirty()

## What he has on, by place.
static func worn() -> Dictionary:
	var w: Dictionary = (O.on if O.wear == "own" else WEAR[O.wear]).duplicate()
	if O.shield: w.shield = O.shield if O.shield is String else "shield"
	for q: String in O.arms:
		if Play.hand_kind_of(q) in Arms.SHOOTS: w.quiver = "quiver"
	return w

## The runes he picked on the rune board (src/ui/runes.gd), as far grown as he said, and full of blood at once if he likes.
static func runes() -> void:
	var S: Dictionary = Play.S
	var R: Dictionary = O.runes
	S.lib = {}
	S.bound = {}
	S.used = {}
	S.blood = {}
	for place: String in R.on:
		var id: String = R.on[place]
		S.lib[id] = 1
		S.bound[place] = id
		S.used[id] = 0.0 if R.step == 0 else float(Runes.DEF[id].grow[R.step - 1])
		if place in Runes.MOVES: S.blood[place] = 1.0 if R.full else 0.0

static func put(kind: String, x: float, z: float, i := 0) -> Foe:
	var o := {"once": true, "see": 60.0, "leash": 80.0, "home": 3.0, "den": [[x, z]], "wk": 1.0}
	o.merge(HARD[O.hard], true)
	if Foes.MEN.has(kind): o.look = Garb.look(O.they, i) if O.they else Beasts.clothes(kind, i)
	var b := Beasts.make(kind, x, z, o)
	b.yaw = atan2(Main.it.hero.p.x - x, Main.it.hero.p.z - z)
	b.st = "graze" if kind == "boar" else "rouse"
	b.t = 0.9
	return b

static func clear() -> void:
	for b: Foe in foes:
		if is_instance_valid(b) and b in Beasts.list: Beasts.gone(b)
	foes = []

static func heal() -> void:
	Fight.heal_to(Play.max_hp())
	Play.S.st = Play.max_st()

static func begin(who: Dictionary) -> void:
	clear()
	_room_for(who)
	if round_ < 2: heal()
	_to_ring()
	var L := []
	for k: String in who:
		for i in who[k]: L.append(k)
	L.sort_custom(func(a: String, b: String) -> bool: return a != "archer" and b == "archer")
	for i in L.size():
		var u: float = (i - (L.size() - 1) / 2.0) * minf(0.5, 2.2 / L.size())
		var r: float = R - 1.0 if L[i] == "archer" else 6.0 if R < 12.0 else 5.0
		foes.append(put(L[i], at.x - sin(u) * r, at.z - cos(u) * r, i))
	Foes.turns.n = O.turns
	for b in foes: b.pack = foes
	st = "fight" if foes else "rest"
	t = 0.0
	for k: String in Fight.stat: Fight.stat[k] = 0
	Snd.say("tell", 1.4, 0.7)

## A ring wide enough for the biggest of them; and night, with torches round it, for those whom daylight turns to stone.
static func _room_for(who: Dictionary) -> void:
	var wide := 11.0
	var dark := false
	for k: String in who:
		wide = maxf(wide, Beasts.KIND[k].get("room", 11.0))
		dark = dark or Beasts.KIND[k].has("day")
	if wide != R or not is_instance_valid(it):
		R = wide
		var q := _place()
		at = Vector3(q.x, Land.height(q.x, q.y), q.y)
		it.free()
		it = Arena.new()
		it.name = "Arena"
		Main.it.add_child(it)
		_clear()
		it._ring()
	if dark == (_day >= 0.0): return
	if dark: _day = Main.it.sky.hour
	Sky3.to(22.9 if dark else _day)
	if not dark: _day = -1.0
	it._torches(dark)

static var _day := -1.0          ## what hour it was before the night was made
var _fires: Array = []

func _torches(on: bool) -> void:
	for q: Array in _fires:
		q[0].queue_free()
		Lights.drop(q[1])
	_fires = []
	if not on: return
	for i in 8:
		var a := (i + 0.5) / 8.0 * TAU
		var p := at + Vector3(sin(a), 0, cos(a)) * (R + 0.9)
		p.y = Land.height(p.x, p.z)
		_stick(p - Vector3(0, 0.2, 0), p + Vector3(0, 1.9, 0), 0.05, 0.04, Color("5a4330"))
		var f := Flame.make(0.42)
		f.position = p + Vector3(0, 1.9, 0)
		add_child(f)
		_fires.append([f, Lights.source(p + Vector3(0, 2.3, 0), 2.2, 19.0, Lights.FIRE, 0.0)])

func _exit_tree() -> void:
	for q: Array in _fires: Lights.drop(q[1])

static func again() -> void:
	if not here or st == "fight" or Main.it.hero.down: return
	fight()

## As it stands on the board.
static func fight() -> void:
	round_ = 0
	gear()
	begin(O.who)

## Round after round, each harder, with a little of his health back between them.
static func rounds() -> void:
	round_ = 1
	begin(ROUNDS[0])

static func count() -> String:
	var s := Fight.stat
	return "%d blows landed, %.0f dealt, %.0f taken, %d parried, %d blocked, %d slipped, %.0f seconds" % [s.hits, s.dealt, s.taken, s.parry, s.block, s.slip, t]

static func _tell(x: String) -> void:
	Fight.ask(UI, "card", [x, count()])
	if round_ == 0: UI.keys([["Enter", "fight again"], ["Esc", "another fight"]], 12.0)

static func tick(dt: float) -> void:
	if not here: return
	if O.runes.full: for place: String in O.runes.on: if place in Runes.MOVES and not RuneMoves.running(): Play.S.blood[place] = 1.0
	# those whose bodies are gone are no longer counted
	for i in range(foes.size() - 1, -1, -1):
		if not is_instance_valid(foes[i]) or foes[i].off: foes.remove_at(i)
	if Main.it.hero.down and st != "fell":
		st = "fell"
		last = "Fell. " + count()
		_after = 2.6
		Play._later.clear()      # here he does not wake at home but gets up in the ring
	if st == "fell":
		_after -= dt
		if _after > 0.0: return
		st = "rest"
		round_ = 0
		clear()
		heal()
		Play.wake_at(at.x, at.z + R - 2.5)
		Main.it.hero.yaw = PI
		_tell("You fell")
	elif st == "fight":
		t += dt
		if O.safe and Fight.hp() < 30.0: Fight.heal_to(30.0)
		if foes.all(func(b: Foe) -> bool: return not b.alive):
			st = "won"
			last = "Won. " + count()
			_after = 1.6
	elif st == "won":
		_after -= dt
		if _after > 0.0: return
		st = "rest"
		_tell("Won")
		if round_ == 0: return
		round_ += 1
		var n: int = round_ - ROUNDS.size()
		var w: Dictionary = ROUNDS[round_ - 1] if n <= 0 else {"captain": 1 + (n >> 2), "sword": 1 + (round_ % 2), "archer": 1, "wolf": round_ % 3}
		Fight.heal_to(minf(Play.max_hp(), Fight.hp() + 35.0))
		begin(w)

# ---------------------------------------------------------------- for the played pieces of shot.gd

## Whom the test commands mean: the first in the ring, else the swordsman in the wood.
static func mark() -> Foe:
	for b in foes:
		if is_instance_valid(b) and b in Beasts.list: return b
	for b: Foe in Beasts.list:
		if b.k == "sword": return b
	return Beasts.list[0]

## ring wolf:2,farmer   the ring with these in it (where it stands already, or made now)
## arm flintAxe,bow     what he has; wear leather; hard still
## at 1.4 wind 0        the first of them so far before him, doing this, his blow number so-and-so
## all rest             every one of them does this
## aim                  he looks at the first of them; aim 0.3: so far aside
## tell name            one line on each of them
static func act(c: String, x: String, y: String) -> void:
	var h: Hero = Main.it.hero
	match c:
		"ring":
			O.who = {}
			for q in x.split(",", false):
				var v := q.split(":")
				O.who[v[0]] = int(v[1]) if v.size() > 1 else 1
			if not here: start()
			begin(O.who)
		"arm":
			O.arms = Array(x.split(",", false)) if x != "none" else []
			gear()
		"shield":
			O.shield = x != "0"
			gear()
		"wear":
			O.wear = x
			gear()
		"hard": O.hard = x
		"at":
			var b := mark()
			var u := Vector3(sin(h.yaw), 0, cos(h.yaw))
			b.p = h.p + u * float(x)
			b.p.y = Frost.bed(b.p.x, b.p.z)
			b._drawn = b.p.y
			b.hx = b.p.x      # it is at home there, wherever he has gone
			b.hz = b.p.z
			b.yaw = atan2(h.p.x - b.p.x, h.p.z - b.p.z)
			b.d = float(x)
			b.v = 0.0
			b.sv = 0.0
			if y == "": return
			b.st = "close" if y != "rest" else "rest"
			b.t = 3.0 if y == "rest" else 0.0
			b.cd = 0.0
			b.see = 0.0
			if y.begins_with("wind"):
				var q: Dictionary = b.K.atk[int(y.substr(4)) if y.length() > 4 else 0]
				if b is Troll: b._wind(q)
				else: Foes._begin(b, q, q.wind)
		"all":
			for b in foes:
				b.st = x
				b.t = 3.0
		"aim":
			var b := mark()
			Main.it.view.yaw = atan2(b.p.x - h.p.x, b.p.z - h.p.z) + float(x)
		"torch":
			Play.S.torch_on = x != "0"
			Play.wear()
		"rune":   # rune hook:2,tooth,1: these in their places, so far grown (1: full of blood at once and always)
			O.runes = {"on": {}, "step": 0, "full": false}
			for q in (x + "," + y).split(",", false):
				var v := q.split(":")
				if Runes.DEF.has(v[0]): O.runes.on[Runes.DEF[v[0]].slot] = v[0]
				elif v[0] == "1": O.runes.full = true
				if v.size() > 1: O.runes.step = int(v[1])
			runes()
		"mark":   # mark dazed: on each of them
			for b in foes: RuneMarks.lay(b, x)
		"weak":   # so much life is left in each of them
			for b in foes: b.hp = float(x)
		"film":   # film name n,gap,wide: moments one after another, what is between him and the first of them, `wide` pixels of it to a tile (640 unless said)
			var v := y.split(",")
			var n := int(v[0])
			var w := int(v[2]) if v.size() > 2 else 640
			var on := 1.0 if v.size() > 3 else 0.5      # film name n,gap,wide,1: the first of them alone in the middle, and he looks after it
			var sheet: Image
			for i in n:
				if on == 1.0:
					Main.it.view.yaw = atan2(mark().p.x - h.p.x, mark().p.z - h.p.z) + 0.25
					await it.get_tree().process_frame
				await RenderingServer.frame_post_draw
				var m := it.get_viewport().get_texture().get_image()
				var seen: Vector2 = Main.it.cam.unproject_position(h.p.lerp(mark().p, on) + Vector3(0, 0.95, 0))
				var mid := Vector2i(seen * Vector2(m.get_size()) / it.get_viewport().get_visible_rect().size) - Vector2i(w, w) / 2
				m = m.get_region(Rect2i(mid.clamp(Vector2i.ZERO, m.get_size() - Vector2i(w, w)), Vector2i(w, w)))
				if sheet == null: sheet = Image.create_empty(w * mini(n, 5), w * ceili(n / 5.0), false, m.get_format())
				sheet.blit_rect(m, Rect2i(0, 0, w, w), Vector2i(i % 5 * w, i / 5 * w))
				for k in int(v[1]): await it.get_tree().process_frame
			sheet.save_png("%s/%s.png" % [Main.it.args.out, x])
		"tell":
			for b in foes:
				if is_instance_valid(b): print("%s %s: %s t %.2f d %.2f hp %.0f open %.1f bal %.0f up %.1f v %.1f" % [x, b.k, b.st if b.alive else "dead", b.t, b.d, b.hp, b.open, b.bal, b.up, b.v])
			print("%s he: hp %.0f, %s" % [x, Fight.hp(), count()])

# ---------------------------------------------------------------- the ring itself

## A round stick between two places, in the game's own colours.
func _stick(a: Vector3, b: Vector3, r0: float, r1: float, c: Color) -> void:
	var u := (b - a).normalized()
	var s := u.cross(Vector3.UP if absf(u.y) < 0.9 else Vector3.RIGHT).normalized()
	var w := u.cross(s)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var col := PackedByteArray()
	var ix := PackedInt32Array()
	for i in 7:
		var e := s * cos(i * TAU / 6.0) + w * sin(i * TAU / 6.0)
		v.append_array([a + e * r0, b + e * r1])
		n.append_array([e, e])
		for j in 2: col.append_array([c.r8, c.g8, c.b8, 0])
		if i: ix.append_array([i * 2 - 2, i * 2 - 1, i * 2, i * 2, i * 2 - 1, i * 2 + 1])
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = v
	o[Mesh.ARRAY_NORMAL] = n
	o[Mesh.ARRAY_CUSTOM0] = col
	o[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o, [], {}, Data.COLOUR)
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = Main.it.things.mats.held
	add_child(mi)

func _ring() -> void:
	var wood := Color("7a5636")
	var cord := Color("b79f74")
	var top := []
	var n := int(20.0 * R / 11.0)
	for i in n:
		var a := (i + 0.5) / n * TAU
		var p := at + Vector3(sin(a), 0, cos(a)) * R
		p.y = Land.height(p.x, p.z)
		var up := p + Vector3(sin(a) * 0.07, 1.28, cos(a) * 0.07)
		_stick(p - Vector3(0, 0.2, 0), up, 0.042, 0.028, wood)
		top.append(up - Vector3(0, 0.16, 0))
	for i in range(1, n):   # open toward the south, where he comes in
		var was: Vector3 = top[i - 1]
		for j in range(1, 6):
			var u := j / 5.0
			var q: Vector3 = (top[i - 1] as Vector3).lerp(top[i], u)
			q.y -= 0.80 * u * (1.0 - u)
			_stick(was, q, 0.014, 0.014, cord)
			was = q
