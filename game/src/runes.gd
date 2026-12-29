class_name Runes
extends RefCounted
## His runes and the altar of his own (docs/runes-rework.md, Robin, 2026-10-23; the rework for three dimensions and what stands of it is mine, 2026-12-29).
## There are eight places in him and one rune in each. Four are moves: the heavy blow, the guard's blow, the dash, the shot and the throw; their runes drink the blood he draws, and full, the next such
## move is the rune's (src/rune_moves.gd). Four are gifts of the body: hand, foot, eye and heart; theirs are always with him (src/rune_gifts.gd). What runes lay on a foe is in src/rune_marks.gd.
## At a season's end a beast is laid on his stones, a storm comes up, three stones rise and he takes one; lightning breaks the others, and by morning the season has turned. The beast decides how strong
## the offer is. Every rune he owns stands as a small stone round the altar, and only there is another woken, with his own blood. A rune grows as it is used, twice.
## Ár and Bear strength (Play.S.runes) are gifts and are always with him.

const LONG := 6                 ## days a season lasts at the least; after that it waits for him (Robin, 2026-10-23)
const FIRE := 9.0               ## a fire of his must burn this near
const YEAR := ["spring", "summer", "autumn", "winter"]
const STRENGTH := ["gentle", "strong", "wild"]
const BEAST := {"boar": "gentle", "deer": "gentle", "wolf": "strong", "bear": "wild"}      ## a troll of any kind: wild (how_strong). A man's blood comes later.
const MOVES := ["heavy", "guard", "dash", "shot"]
const GIFTS := ["hand", "foot", "eye", "heart"]
const PLACE := {"heavy": "Heavy blow", "guard": "Guard's blow", "dash": "Dash", "shot": "Shot and throw", "hand": "Hand", "foot": "Foot", "eye": "Eye", "heart": "Heart"}
## What he does to use a place, said with the key; and for a gift what it is about.
const HOW := {"heavy": ["Left mouse", "held"], "guard": ["Right mouse", "Left mouse"], "dash": ["Q"], "shot": ["Right mouse", "Left mouse"], "hand": "how you strike", "foot": "how you move", "eye": "what you see and find", "heart": "what you can bear"}
const AGE := ["Newly cut", "Blooded", "Deep"]      ## a rune's three steps, in words
## slot: its place. how: how strong a beast calls it up. n: its name; x: what it does; up: what more it does when it has grown once, and twice (no numbers in the words; Lorne, LD: LORE? for those of
## 2026-12-29). fill: so many landed blows until a move is ready. grow: so many uses until it has grown. lays, bites: the marks it leaves and those it does more to. The rest its numbers, by step.
## The Cat's Hush and the Blood-debt are Robin's names (2026-10-24); the Raven-feeder and Berry-blood Robin chose from the Lore Director's (2026-12-28); the Keen Eye is the canon's.
const DEF := {
	# the heavy blow
	"stoneBiter": {"n": "The Stone-biter", "slot": "heavy", "how": "gentle", "x": "The ground breaks up in a line of rock before you.", "up": ["The rock runs further.", "And it throws the dazed into the air."],
		"fill": 5, "grow": [10, 35], "bites": ["dazed"], "long": [8.0, 11.0, 14.0], "d": 16.0},
	"whirl": {"n": "The Whirl", "slot": "heavy", "how": "gentle", "x": "You turn a full turn and throw back all who stand round you.", "up": ["You reach further.", "And you turn twice."],
		"fill": 5, "grow": [10, 35], "bites": ["burning"], "reach": [2.9, 3.5, 3.5], "d": 1.5},
	"reaper": {"n": "The Reaper's wind", "slot": "heavy", "how": "strong", "x": "The blow leaves your blade and goes on through all in its way.", "up": ["It goes further.", "And it comes back."],
		"fill": 6, "grow": [10, 35], "lays": ["bleeding"], "bites": ["burning"], "long": [13.0, 19.0, 19.0], "d": 15.0},
	"thor": {"n": "Thor's blow", "slot": "heavy", "how": "wild", "x": "Lightning falls on the one you strike.", "up": ["It leaps on to one beside him and sets them alight.", "It leaps to three."],
		"fill": 7, "grow": [10, 35], "lays": ["dazed", "burning"], "d": 34.0, "on": [0, 1, 3]},
	"hawk": {"n": "The Hawk's stoop", "slot": "heavy", "how": "wild", "x": "You spring high and come down on the one you look at.", "up": ["You spring further.", "And all round him are thrown down."],
		"fill": 6, "grow": [10, 35], "lays": ["afraid"], "far": [9.0, 13.0, 13.0], "up_by": [9.6, 11.2, 11.2], "ring": [2.6, 2.8, 4.2], "d": 16.0},
	# the guard's blow
	"ram": {"n": "The Ram", "slot": "guard", "how": "gentle", "x": "You rush behind your shield and carry a man with you into whatever stands behind him.", "up": ["You take two.", "And you rush further."],
		"fill": 4, "grow": [10, 35], "lays": ["dazed"], "bites": ["afraid"], "long": [0.55, 0.55, 0.85], "most": [1, 2, 3], "d": 18.0},
	"hook": {"n": "The Hook", "slot": "guard", "how": "gentle", "x": "A line drags the one you look at to your feet, and his shield is torn aside.", "up": ["It reaches further.", "It takes two."],
		"fill": 4, "grow": [10, 35], "bites": ["dazed"], "far": [9.0, 15.0, 15.0], "most": [1, 1, 2]},
	"cast": {"n": "The Shield-cast", "slot": "guard", "how": "strong", "x": "Your shield flies, bounds off two and comes back to your arm.", "up": ["It bounds off three.", "It bounds off five."],
		"fill": 5, "grow": [10, 35], "bites": ["afraid"], "most": [2, 3, 5], "d": 13.0},
	"cry": {"n": "The War-cry", "slot": "guard", "how": "wild", "x": "All who hear you are afraid, and their shields sink.", "up": ["It is heard further off.", "And your breath comes back."],
		"fill": 6, "grow": [10, 35], "lays": ["afraid"], "far": [9.0, 15.0, 15.0]},
	# the dash
	"hare": {"n": "The Hare's leap", "slot": "dash", "how": "gentle", "x": "Your dash is a leap, from the ground or in the air.", "up": ["Higher.", "And you may leap once more before you land."],
		"fill": 4, "grow": [15, 50], "up_by": [8.6, 10.0, 10.0]},
	"goat": {"n": "The Goat's foot", "slot": "dash", "how": "gentle", "x": "You run straight up rock too steep to climb.", "up": ["Higher.", "Higher still."],
		"fill": 3, "grow": [12, 40], "high": [6.0, 10.0, 16.0]},
	"seal": {"n": "The Seal's way", "slot": "dash", "how": "strong", "x": "In water you shoot forward, and out of it. On land you slide and take their legs.", "up": ["Further.", "And they lie dazed."],
		"fill": 4, "grow": [15, 50], "lays": ["dazed"], "long": [0.75, 1.0, 1.0]},
	"shadow": {"n": "The Shadow", "slot": "dash", "how": "strong", "x": "You are gone from their eyes a moment. Your first blow then strikes as from behind.", "up": ["For longer.", "And it kills the one who bleeds."],
		"fill": 5, "grow": [15, 50], "bites": ["bleeding", "afraid"], "t": [3.0, 5.0, 5.0]},
	"raven": {"n": "The Raven's cloak", "slot": "dash", "how": "wild", "x": "You spring up and glide on your cloak, wherever you look.", "up": ["Further.", "As far as the wind holds."],
		"fill": 5, "grow": [15, 50], "t": [5.0, 9.0, 20.0]},
	# the shot and the throw
	"pin": {"n": "The Pin", "slot": "shot", "how": "gentle", "x": "Your shot nails him to the ground, or to the tree behind him.", "up": ["He stays longer.", "Longer still."],
		"fill": 3, "grow": [10, 35], "lays": ["bleeding"], "t": [4.0, 6.0, 9.0]},
	"rain": {"n": "The Rain", "slot": "shot", "how": "strong", "x": "Where your shot falls, arrows fall after it from the sky.", "up": ["More of them.", "As thick as hail."],
		"fill": 4, "grow": [10, 35], "bites": ["bleeding"], "n_": [4, 7, 12], "d": 13.0},
	"homing": {"n": "The Homecoming", "slot": "shot", "how": "strong", "x": "What you throw comes back to your hand through whoever stands between. An arrow turns and finds one more.", "up": ["Two more.", "All who bleed."],
		"fill": 3, "grow": [10, 35], "bites": ["bleeding"], "most": [1, 2, 6]},
	"fire": {"n": "The Fire-bringer", "slot": "shot", "how": "strong", "x": "Your shot bursts into flame where it strikes.", "up": ["Wider.", "And the ground burns on."],
		"fill": 4, "grow": [10, 35], "lays": ["burning"], "wide": [2.2, 3.2, 3.6], "d": 10.0},
	"line": {"n": "The Spider's line", "slot": "shot", "how": "wild", "x": "Your shot draws you after it to where it strikes.", "up": ["From further off.", "And you land on him like a stone."],
		"fill": 3, "grow": [10, 35], "far": [22.0, 38.0, 38.0], "d": 20.0},
	# the hand
	"bloodlust": {"n": "The Raven-feeder", "slot": "hand", "how": "gentle", "x": "Each beast or man you bring down closes your wounds a little.", "up": ["More, if he bled.", "And your breath comes back."],
		"grow": [12, 40], "bites": ["bleeding"], "heal": 0.05},
	"running": {"n": "The Running blade", "slot": "hand", "how": "gentle", "x": "A blow struck out of a sprint bites deeper and throws him back.", "up": ["He bleeds.", "And it opens his guard."],
		"grow": [15, 50], "lays": ["bleeding"], "k": 1.5},
	"height": {"n": "The High hand", "slot": "hand", "how": "strong", "x": "Struck from above, from a height or out of a leap, they go down.", "up": ["Harder, the higher you came from.", "And the dazed do not get up."],
		"grow": [12, 40], "bites": ["dazed"], "k": 1.4},
	"tooth": {"n": "The Wolf's tooth", "slot": "hand", "how": "strong", "x": "Your third blow on the same one leaves him bleeding.", "up": ["Your second does.", "And he bleeds for longer."],
		"grow": [15, 50], "lays": ["bleeding"], "n_": [3, 2, 2]},
	# the foot
	"catFoot": {"n": "The Cat's Hush", "slot": "foot", "how": "gentle", "x": "You creep nearly as fast as you walk, and ears must be close to hear you.", "up": ["Closer still.", "And you creep as fast as you run."],
		"grow": [200, 700], "pace": [3.6, 3.6, 4.4], "hear": [0.34, 0.22, 0.22]},
	"landing": {"n": "The Heavy landing", "slot": "foot", "how": "gentle", "x": "Leap from a height, and the ground throws back whoever stands where you land.", "up": ["They lie dazed.", "And from higher, further."],
		"grow": [8, 30], "lays": ["dazed"], "d": 9.0},
	"hunterStride": {"n": "The Hunter's stride", "slot": "foot", "how": "strong", "x": "No wild beast goes for you unless you struck it first. Only the Old Man does.", "up": ["Deer do not run from you until you strike.", "And the Old Man lets you be."], "grow": [6, 20]},
	"ull": {"n": "Ull's shoes", "slot": "foot", "how": "strong", "x": "Snow, ice and steep ground do not slow you. Downhill you fly.", "up": ["On snow you are quicker than on grass.", "And you run on without breath, downhill."],
		"grow": [400, 1400]},
	# the eye
	"sugar": {"n": "Berry-blood", "slot": "eye", "how": "gentle", "x": "Berries you pick quicken your step a while, or until a blow lands on you.", "up": ["For longer.", "And no blow ends it."], "grow": [25, 80], "run": 0.12, "t": [120.0, 240.0, 240.0]},
	"tracker": {"n": "The Tracker", "slot": "eye", "how": "gentle", "x": "You see the tracks of beasts, and where they lead.", "up": ["From further off.", "Of wolves and bears too."], "grow": [8, 25], "far": [70.0, 130.0, 130.0]},
	"archer": {"n": "The Archer's eye", "slot": "eye", "how": "gentle", "x": "As you aim, you see where it will fall.", "up": ["Your hand is steadier.", "And you draw quicker."], "grow": [30, 100]},
	"keenEye": {"n": "The Keen Eye", "slot": "eye", "how": "strong", "x": "Beasts close by show on the small map before you see them.", "up": ["From further off.", "Men too."], "grow": [15, 50], "far": [45.0, 70.0, 70.0]},
	"sight": {"n": "The Raven's sight", "slot": "eye", "how": "strong", "x": "Stand still, and you see who is there and what lies there, through wall and rock.", "up": ["Further.", "And it stays with you as you walk."], "grow": [20, 70], "far": [22.0, 36.0, 36.0]},
	# the heart
	"bloodDebt": {"n": "The Blood-debt", "slot": "heart", "how": "gentle", "x": "More of what a blow took can be struck back, and you have longer to do it.", "up": ["Longer.", "All of it."], "grow": [25, 90], "k": [2.0, 2.0, 3.0], "t": [1.5, 2.2, 2.2]},
	"grudge": {"n": "The Grudge", "slot": "heart", "how": "gentle", "x": "A blow that lands on you fills your moves with blood, as your own blows do.", "up": ["Twice as much.", "Even one you caught on the shield."], "grow": [15, 50]},
	"stoneGuard": {"n": "The Stone guard", "slot": "heart", "how": "strong", "x": "Your shield stops more of every blow.", "up": ["And costs you less breath.", "And who strikes it is thrown back."], "grow": [25, 90], "through": [0.5, 0.5, 0.35]},
	"einherjar": {"n": "The Unfallen", "slot": "heart", "how": "wild", "x": "Once a day the blow that should have felled you does not, and those round you give way.", "up": ["You rise with more of your health.", "And your moves are full."], "grow": [1, 4], "lays": ["afraid"], "heal": [0.25, 0.5, 0.5]}}
const COST := 5.0               ## the blood a rune is woken with

static var _rite := {}          ## {t, a: the altar, offer: [ids], up: [[id, MeshInstance3D, place]], took: null or id, u: since he took it}
static var _beast: Variant = null
static var _shelf := []         ## the stones of his library: [id, MeshInstance3D, place]
static var _sig := ""

static func start() -> void:
	_rite = {}
	_beast = null
	_shelf = []
	_sig = ""
	var o = Play.S.c1.get("own")
	if o:
		var b = Beasts.make(o.k, o.x, o.z, {"once": true})
		b.hp = 0
		b.st = "dead"
		_lay(b, o)

# ---- their signs (tools/sculpt/runesigns.json, through tools/ui/signs.py) ----

static var _signs := {}         ## game/ui/art/signs.json: {w, h, cols, signs: {id: strokes}}
static var _sheet: Image
static var _drawn := {}

## The lines a rune's sign is cut with, on a field 10 wide and 14 high, y down: [PackedVector2Array].
static func strokes(id: String) -> Array:
	if _signs.is_empty(): _signs = JSON.parse_string(FileAccess.get_file_as_string("res://ui/art/signs.json"))
	return _signs.signs.get(id, []).map(func(l): return PackedVector2Array(l.map(func(p): return Vector2(p[0], p[1]))))

## The sign as a picture, white on clear, 232 by 304 with its mipmaps (18 points a step of the field, the sign in the middle). Null for one that has none.
static func sign(id: String) -> ImageTexture:
	if not _drawn.has(id):
		strokes(id)
		var i: int = _signs.signs.keys().find(id)
		if i < 0: return null
		if _sheet == null:
			_sheet = (load("res://ui/art/signs.png") as Texture2D).get_image()
			if _sheet.is_compressed(): _sheet.decompress()
			_sheet.convert(Image.FORMAT_RGBA8)
		var w := int(_signs.w)
		var h := int(_signs.h)
		var one := _sheet.get_region(Rect2i(i % int(_signs.cols) * w, i / int(_signs.cols) * h, w, h))
		one.generate_mipmaps()
		_drawn[id] = ImageTexture.create_from_image(one)
	return _drawn[id]

# ---- what he has ----

static func has(id: String) -> bool: return Play.S.lib.has(id)
static func on(id: String) -> bool: return Play.S.bound.get(DEF[id].slot) == id
static func in_place(slot: String) -> String: return Play.S.bound.get(slot, "")
static func of(slot: String) -> Array: return DEF.keys().filter(func(id: String) -> bool: return DEF[id].slot == slot)

## How far it has grown: 0, 1 or 2.
static func step(id: String) -> int:
	var n := float(Play.S.used.get(id, 0.0))
	return 0 if n < DEF[id].grow[0] else 1 if n < DEF[id].grow[1] else 2

## A number of its, as it is now that it has grown so far.
static func num(id: String, what_: String) -> float:
	var v: Variant = DEF[id][what_]
	return float(v[step(id)] if v is Array else v)

## How far on its way to the next step, 0 to 1; 1 when there is none.
static func grown(id: String) -> float:
	var n := float(Play.S.used.get(id, 0.0))
	var g: Array = DEF[id].grow
	return 1.0 if n >= g[1] else (n - g[0]) / (g[1] - g[0]) if n >= g[0] else n / float(g[0])

## It has been of use to him; now and then it grows by that, and he is told.
static func used(id: String, n := 1.0) -> void:
	if not DEF.has(id): return
	var was := step(id)
	Play.S.used[id] = float(Play.S.used.get(id, 0.0)) + n
	if step(id) == was: return
	Snd.say("wake", 3.0)
	UI.card(DEF[id].n, DEF[id].up[was])
	Play.did("rune:grown")

## His: from the altar, from a stone in the world, or by whoever gives it.
static func give(id: String) -> void:
	Play.S.lib[id] = 1
	if not Play.S.bound.has(DEF[id].slot): bind(id)

static func bind(id: String) -> void:
	if DEF[id].slot in MOVES and Play.S.bound.get(DEF[id].slot) != id: Play.S.blood[DEF[id].slot] = 0.0
	Play.S.bound[DEF[id].slot] = id

## For the book: [{id, n, x, slot, on}], the gifts first.
static func list() -> Array:
	var o := []
	if Play.S.runes.has("ar"): o.append({"id": "ar", "n": "Ár", "x": Text.file("ui")["rune.ar.gives"], "slot": "", "on": true})
	if Play.S.runes.has("strong"): o.append({"id": "strong", "n": Text.file("ui")["rune.strong"], "x": Text.file("ui")["rune.strong.gives"], "slot": "", "on": true})
	for id: String in Play.S.lib:
		if DEF.has(id): o.append({"id": id, "n": DEF[id].n, "x": DEF[id].x, "slot": DEF[id].slot, "on": on(id)})
	return o

# ---- what they do, asked by the systems they change ----

static func creep(pace: float) -> float:
	if not on("catFoot"): return pace
	used("catFoot", Fight.real * 1.0 if Main.it.hero.speed > 0.5 else 0.0)
	return num("catFoot", "pace")
static func hush(far: float) -> float: return far * num("catFoot", "hear") if on("catFoot") else far
static func owed(d: float) -> float: return d * (num("bloodDebt", "k") if on("bloodDebt") else 1.0)
static func owed_for(t: float) -> float: return t * (num("bloodDebt", "t") if on("bloodDebt") else 1.0)
static func guard(k: float) -> float:
	if not on("stoneGuard"): return k
	used("stoneGuard")
	if step("stoneGuard") > 0: Play.S.st = minf(Play.max_st(), Play.S.st + Fight.COST.block * 0.6)
	return k * num("stoneGuard", "through")
## Whether the wild lets him be: not one he has struck, nor a man, nor the Old Man.
static func spared(b: Foe) -> bool: return b.grudge <= 0.0 and on("hunterStride") and not b.K.has("man") and not b.K.has("boss")

static func picked(k: String) -> void:
	if k != "berry" or not on("sugar"): return
	var b: Dictionary = Play.S.buffs.get("berries", {"hp": 0, "st": 0, "t": 0.0})
	b.run = DEF.sugar.run
	b.t = maxf(b.t, num("sugar", "t"))
	Play.S.buffs.berries = b
	used("sugar")

## A blow has landed on him.
static func struck() -> void:
	if Play.S.buffs.has("berries") and not (on("sugar") and step("sugar") > 1): Play.S.buffs.berries.erase("run")
	RuneGifts.struck()

static func quick() -> float:
	return (1.0 + float(Play.S.buffs.get("berries", {}).get("run", 0.0))) * RuneGifts.pace()

static func fell() -> void: RuneGifts.fell()

# ---- the year ----

## Whether the season is at its end and waits for him. The village's own blót turns the first.
static func due() -> bool:
	return Play.S.c1.get("blot", 0) > 2 and not Play.S.c1.get("due") and int(Play.S.day.n) - int(Play.S.turned) >= LONG

static func next() -> String: return YEAR[(YEAR.find(Play.S.season) + 1) % 4]

## The night after a blót.
static func turn() -> void:
	Play.S.season = next()
	Play.S.turned = int(Play.S.day.n)
	var line: String = Text.lines("line.year.opens")[YEAR.find(Play.S.season)]
	UI.card(str(Play.S.season).capitalize(), line.substr(line.find(")") + 2))

# ---- the altar ----

static func riting() -> bool: return not _rite.is_empty()

## His own rite waits for him as long as he likes (the stones stand until he takes one), but the storm, its music and its hush are only there, not on the next island.
static func at_rite() -> bool: return _here() > 0.0
static func _here() -> float:
	if _rite.is_empty(): return 0.0
	return 1.0 - smoothstep(35.0, 70.0, _far(_rite.a, Main.it.hero.p))

static func _far(a: Variant, p: Vector3) -> float: return Vector2(a.x - p.x, a.z - p.z).length()

static func altar(p: Vector3, near := 3.4) -> Variant:
	for q in Build.pieces:
		if q.k == "altarO" and _far(q, p) < near: return q
	return null

static func _fire_by(a: Variant) -> bool:
	return Build.fires().any(func(f): return Vector2(f.x - a.x, f.z - a.z).length() < FIRE)

## A place by the altar: so far to his side, so far out before it (the side away from the sea of stones).
static func _by(a: Variant, side: float, out: float) -> Vector3:
	var s := sin(a.a)
	var c := cos(a.a)
	var x: float = a.x + c * side + s * out
	var z: float = a.z - s * side + c * out
	return Vector3(x, Land.height(x, z), z)

## With a beast on his shoulders, at his own stones.
static func carry(p: Vector3) -> Variant:
	var b = Fight.carrying()
	var a = altar(p)
	if b == null or a == null or riting() or Play.S.c1.has("own") or how_strong(b.k) == "": return null
	return {"label": "Lay it on the altar", "x": a.x, "y": a.y + 1.8, "z": a.z, "go": func():
		if not due(): UI.note("The season has days left in it")
		elif not _fire_by(a): UI.note("A fire must burn by the stones")
		else:
			var o := {"k": b.k, "x": a.x, "y": a.y, "z": a.z, "a": a.a}
			Play.S.c1.own = o
			_lay(Fight.hand_over(), o)
			Snd.say("lay", 1.2)
			Play.save()}

static func _lay(b: Foe, o: Dictionary) -> void:
	_beast = b
	Beasts.lay(b, Vector3(o.x, o.y + 1.02, o.z), o.a + PI / 2.0)
	Fight.lay_on(b, Borne.slab(o))

## The stones are gone from under it: the beast lies on the ground there, and he may lay it on others.
static func let_go() -> void:
	var o = Play.S.c1.get("own")
	if o == null: return
	Play.S.c1.erase("own")
	if _beast: Beasts.set_down(_beast, o.x, o.z)
	_beast = null

static func what(add: Callable, p: Vector3) -> void:
	for q in _rite.get("up", []):
		if _rite.took == null and _far(q[2], p) < 1.8: add.call("Take " + str(DEF[q[0]].n).replace("The ", "the "), q[2].x, q[2].y + 1.25, q[2].z, -1.2 + _far(q[2], p), _take.bind(q[0]), {"sub": DEF[q[0]].x})
	if riting(): return
	var a = altar(p, 3.2)
	if a and Play.S.c1.has("own"): add.call("Hold the blót", a.x, a.y + 2.0, a.z, -0.4, hold.bind(a))
	for q in _shelf:
		if _far(q[2], p) < 1.3:
			var bound := on(q[0])
			var go := func(): pass
			if not bound: go = _wake.bind(q)
			add.call(str(DEF[q[0]].n) if bound else "Wake " + str(DEF[q[0]].n).replace("The ", "the "), q[2].x, q[2].y + 0.95, q[2].z, 0.2 + _far(q[2], p), go, {"sub": DEF[q[0]].x, "dull": bound})

# ---- the rite ----

## How strong a rune the blood of one calls up; "" for one that is no offering.
static func how_strong(kind: String) -> String: return "wild" if kind.begins_with("troll") else BEAST.get(kind, "")

## What the storm offers for such a beast: three he has not, those as strong as it is first and then the weaker; and of those, first what sits where he has nothing yet.
static func offer(kind: String) -> Array:
	var o := []
	var most := maxi(0, STRENGTH.find(how_strong(kind)))
	for i in range(most, -1, -1):
		var l := DEF.keys().filter(func(id: String) -> bool: return DEF[id].how == STRENGTH[i] and not has(id))
		l.shuffle()
		var places := {}
		for id: String in Play.S.lib: if DEF.has(id): places[DEF[id].slot] = 1
		for pass_ in 2:      # one for each place first, or three of a kind would be no choice
			for id: String in l:
				if id in o or pass_ == 0 and places.has(DEF[id].slot): continue
				o.append(id)
				places[DEF[id].slot] = 1
	return o.slice(0, 3)

static func hold(a: Variant) -> void:
	UI.fade(func():
		var D: Dictionary = Play.S.day
		if D.t < 19.7 and D.t > 4.0: D.t = 19.7
		var h: Hero = Main.it.hero
		h.p = _by(a, 0.0, 4.4)
		h.drawn = h.p.y
		h.yaw = a.a + PI
		Main.it.view.yaw = h.yaw
		Main.it.view.pitch = 0.10
		_rite = {"t": -1.0, "a": a, "offer": offer(Play.S.c1.own.k), "up": [], "took": null, "u": 0.0}, 0.8)

static func _once(k: String, when: float) -> bool:
	if _rite.t < when or _rite.has(k): return false
	_rite[k] = true
	return true

static func _rite_tick(dt: float) -> void:
	var q := _rite
	var a: Dictionary = q.a
	q.t += dt
	if not q.has("eye"):
		if q.t >= 8.0: q.eye = true
		Ch1.watch(a, q.t, a.a, 8.0)
	if _once("blood", 0.8):
		Snd.say("cut", 0.8)
		Bits.burst("blood", Vector3(a.x, a.y + 1.2, a.z), 16)
	if _once("word", 0.3): Ch1.arnor_by("line.year.blot." + next())
	if _once("wind", 1.6): Snd.say("rise", 2.2)
	if _once("far", 4.6): Ch1._lightning(a.x - 46.0, a.z - 60.0, 0.4)
	if _once("hit", 6.4):
		var w := _by(a, 0.0, 2.1)
		Ch1._lightning(w.x, w.z)
		var n: int = q.offer.size()
		for i in n:
			var side := (i - (n - 1) / 2.0) * 1.5
			var at := _by(a, side, 2.3 - absf(side) * 0.25)
			q.up.append([q.offer[i], Ch1._stand("rune_" + q.offer[i], 0.85, at - Vector3(0, 1.0, 0), Vector3(0, a.a + side * 0.12, 0)), at])
			Bits.burst("dust", at + Vector3(0, 0.1, 0), 14, 0.8)
	for e in q.up:   # they come up out of the ground
		if e[1].position.y < e[2].y - 0.04: e[1].position.y = move_toward(e[1].position.y, e[2].y - 0.04, dt * 0.9)
	if _once("awe", 7.6): Ch1.arnor_by("line.altar.storm")
	if q.took == null and q.t > 9.0 and q.offer.is_empty(): _take("")   # he owns them all: the season turns all the same
	var out := 0.0
	if q.took != null:
		q.u += dt
		var i := 0
		for e in q.up:
			if e[0] == q.took: continue
			i += 1
			if q.u > 0.35 + i * 0.4 and is_instance_valid(e[1]) and e[1].visible:
				Ch1._lightning(e[2].x, e[2].z)
				Bits.burst("stone", e[2] + Vector3(0, 0.5, 0), 26, 0.6, 1.2)
				Snd.at("break", e[2], 1.4, 0.8)
				e[1].visible = false
		out = clampf((q.u - 2.4) / 5.0, 0.0, 1.0)
	Main.it.storm(clampf((q.t - 1.2) / 4.4, 0.0, 1.0) * (1.0 - out) * _here())
	if out < 1.0: return
	Main.it.storm(0.0)
	for e in q.up: e[1].queue_free()
	_rite = {}
	_sig = ""
	Play.save()

static func _take(id: String) -> void:
	_rite.took = id
	Play.S.c1.erase("own")
	Play.S.c1.due = 1
	if _beast: Beasts.gone(_beast)
	_beast = null
	if id:
		give(id)
		Play.hero().act("pickup", {"from": 0.07, "to": 0.46, "dur": 0.8, "hit": 0.5, "root": true})
		Snd.say("wake", 5.0)
		Play.later(1.7, func(): UI.card(DEF[id].n, DEF[id].x))
	Play.did("rite:own")
	Play.save()

# ---- the stones round the altar: his library ----

static func _wake(q: Array) -> void:
	if Fight.hp() <= COST + 1.0: return UI.note("You have no blood to spare")
	Play.hero().act("pickup", {"from": 0.07, "to": 0.46, "dur": 1.1, "hit": 0.5, "root": true, "on": func():
		Fight.heal_to(Fight.hp() - COST)
		bind(q[0])
		Snd.say("drip", 6.0)
		Bits.burst("blood", q[2] + Vector3(0, 0.6, 0), 10, 0.3)
		_sig = ""
		UI.card(DEF[q[0]].n, DEF[q[0]].x)
		Play.save()})

## They stand in a bow behind the altar, those that are awake red with blood.
static func _set_shelf() -> void:
	var a = null
	for q in Build.pieces:
		if q.k == "altarO": a = q
	var sig := "%s %s %s" % [[a.x, a.z, a.a] if a else [], Play.S.lib.keys(), Play.S.bound.values()]
	if sig == _sig: return
	_sig = sig
	for q in _shelf: q[1].queue_free()
	_shelf = []
	if a == null: return
	var n: int = Play.S.lib.size()
	var i := 0
	for id: String in Play.S.lib:
		var u := (i - (n - 1) / 2.0) * 0.42
		var at := _by(a, sin(u) * 2.7, -cos(u) * 2.5)
		var m := Ch1._stand("rune_" + id + ("" if on(id) else "_off"), 0.62 + 0.05 * (i % 3), at - Vector3(0, 0.05, 0), Vector3(0.05, a.a - u * 0.7, 0.04 * (i % 2)))
		_shelf.append([id, m, at])
		i += 1

static var _t := 0.0
static func tick(dt: float) -> void:
	if riting(): _rite_tick(dt)
	_t -= dt
	if _t < 0.0:
		_t = 0.6
		var o = Play.S.c1.get("own")
		if o and not riting() and altar(Vector3(o.x, 0, o.z), 1.0) == null: let_go()
		_set_shelf()
