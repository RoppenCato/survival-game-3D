class_name UiNames
extends Control
## The name of whoever he looks at from near by, over their head, and what they are under it (Robin, 2026-12-31: "I also think it would be good if you see the name of the person when you walk close").
## One at a time: who stands nearest the middle of what he sees; while one takes over from another there are two for half a second, never more. It comes softly within 6 m once he has kept his eyes on them
## for a moment, so that nothing shows as he runs by, is half as strong there as at 3.5 m, and goes at 7.5 m. No plate, no colour that means anything, as large on the glass near as far.
## It stays off when there is something else to see to: a fight, a raid, the rite, a talk, a board, building, aiming, sneaking. It makes way for what stands on the glass already (the prompt under it,
## the ! over it, health, numbers) by sliding, never by leaping. The numbers and the manner are mine; docs/reference-life.md, 4, has what they lean on.
##
## Whoever is to have a name and is neither of a village, a fellow nor Arnor: put them in `more` (x, y, z, fig, and called() -> {name, calling, unknown}). `unknown` true: the calling alone is shown until he has
## talked with them, then the name for good (Folk.Soul.more may say it too). `doing` on a fellow or in a soul's `more` stands in the calling's place ("mending nets").

const COMES := 6.0              ## metres from him
const GOES := 7.5
const FULL := 3.5               ## from here on in it is at its strongest
const CONE := 25.0              ## degrees to either side of the middle of what he sees
const LOSES := 33.0             ## who has the name keeps it so far out
const WAITS := 0.25             ## seconds he looks before it begins to come
const IN := 0.25
const OUT := 0.5
const PET := 2.4                ## a dog's or a cat's only when he stands beside it
const NAME := 20
const UNDER := 16
const MOST := 62.0             ## units it goes up out of the way of something; where that does not do it, it fades
const BREATH := [[11, 0.11], [7, 0.24], [4, 0.66]]      ## how thick, how dark
const HIDES := 34.0             ## so far under the top of his own head theirs is wholly behind him (they sit there): the name over him would seem to be his
const CROWD := 4                ## no more than so many at once where he has asked for all near him

static var more: Array = []      ## others who have a name: see above
static var shown: Array = []     ## what stood on the glass in the last picture, for the tests: {who, name, calling, r, a, d}

## The letters of one, drawn once; after that they are only moved and faded. The bone and the dark round it lie apart, for the dark fades later: a faint name over snow is read by its edge.
class Letters extends Node2D:
	var name_ := ""
	var calling := ""
	var size := Vector2.ZERO
	var bone := Node2D.new()
	func _init() -> void:
		add_child(bone)
		draw.connect(_write.bind(self, true))
		bone.draw.connect(_write.bind(bone, false))
	func say(n: String, c: String, s: Vector2) -> void:
		name_ = n
		calling = c
		size = s
		queue_redraw()
		bone.queue_redraw()
	func fade(a: float) -> void:
		if absf(bone.modulate.a - a) < 0.004: return
		bone.modulate.a = a
		self_modulate.a = pow(a, 0.55)
	func _write(c: Node2D, dark: bool) -> void:
		if name_ == "": return _row(c, dark, UiNames.alone(calling), size.y - 5.0, UNDER + 2, UiLook.CREAM, UiLook.bold_italic)
		_row(c, dark, name_, 17.0, NAME, UiLook.BRIGHT, UiLook.bold)
		if calling: _row(c, dark, calling, size.y - 5.0, UNDER, Color(UiLook.CREAM, 0.92), UiLook.italic)
	func _row(c: Node2D, dark: bool, s: String, y: float, n: int, colour: Color, f: Font) -> void:
		var p := Vector2((size.x - UiLook.wide(s, n, f)) / 2.0, y)
		if not dark: c.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, n, colour)
		else: for e: Array in BREATH: c.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, n, e[0], Color(UiLook.EDGE, e[1]))

class Tag:
	var who: Object
	var name_ := ""
	var calling := ""
	var a := 0.0                 ## 0 to 1, how far it has come
	var on := false
	var quick := 1.0             ## how much faster than softly it goes
	var strong := 0.0            ## by how far off they are
	var room := 1.0              ## 0 where there is no place for it on the glass
	var up := 0.0                ## how far it has moved up out of the way
	var by := 0.0                ## how much it stands on the prompt that is theirs, and where that is from their head
	var prompt := Vector2.ZERO
	var head := Vector3.ZERO     ## where the crown of their head is from where they stand
	var crown := 0.26            ## how far that is over the joint of the neck
	var new_ := true
	var r := Rect2()
	var size := Vector2.ZERO
	var d := 0.0
	var letters: Letters
	var to := Vector3.ZERO       ## where the crown was last found, and how long until it is looked for again
	var due := 0.0

var tags: Array[Tag] = []        ## the first is the one he looks at
var _cands: Array = []           ## who could have one now: {who, d, s: how far from what he looks at, less is better}
var _sight := {}                 ## of those: whether they are seen, and when that was looked at
var _next: Object = null
var _next_t := 0.0
var _look_t := 0.0
var _off := true
var _hunt := false
var _hunt_t := 0.0
var _clock := 0.0

func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE

# ---------------------------------------------------------------- who

## The people about him who have a name or a calling, and are awake.
func _look() -> void:
	_cands = []
	var h: Hero = Main.it.hero
	var how: String = UI.choices.names
	if _clock > _hunt_t:      # every beast of the land is asked for it: three times a second is enough
		_hunt_t = _clock + 0.3
		_hunt = Fight.hunted()
	_off = how == "none" or _hunt or busy()
	if _off: return
	for v: Folk.Place in Folk._places:
		if v.on: for q: Folk.Soul in v.who: if q.d < GOES and not (q.st == "stay" and q.spot != null and q.spot.bed != null): _may(q, h, q.d)
	for g: Dictionary in Company._who: if not g.q.v.on and g.q.d < GOES: _may(g.q, h, g.q.d)      # who sits with Gamli of an evening: his own village sleeps meanwhile
	var A: Smith = Main.it.smith
	if A and A.d < GOES: _may(A, h, A.d)
	var B: Smith = Main.it.butcher
	if B and B.d < GOES: _may(B, h, B.d)
	for f: Fellow in Fellow.crew: if f.mood != "down" and is_instance_valid(f.b) and _off_him(f.b.p) < GOES: _may(f, h, _off_him(f.b.p))
	if Raid.here != "": for m: RaidMen in Raid.men: if m.mood != "asleep" and is_instance_valid(m.b) and _off_him(m.b.p) < GOES: _may(m, h, _off_him(m.b.p))      # a guarded place he walks about in at peace
	for q: Pets.Pet in Pets.list: if q.d < PET and q.told: _may(q, h, q.d)
	for q: Object in more:
		if not is_instance_valid(q): continue
		if _off_him(at(q)) < GOES: _may(q, h, _off_him(at(q)))
	_cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.s < b.s)

static func _off_him(p: Vector3) -> float: return Vector2(p.x - Main.it.hero.p.x, p.z - Main.it.hero.p.z).length()

## Whether he looks at this one, and how straight.
func _may(q: Object, h: Hero, d: float) -> void:
	var cam: Camera3D = Main.it.cam
	var p := at(q)
	if absf(p.y - h.p.y) > 2.4 or q == Murmurs.who: return      # what he says stands there
	var f := -cam.global_basis.z
	var ahead := Vector2(f.x, f.z).normalized()
	var from := Vector2(p.x - cam.global_position.x, p.z - cam.global_position.z)
	var off := absf(rad_to_deg(ahead.angle_to(from)))
	var t := _of(q)
	var has := t != null and t.on
	var before := ahead.dot(Vector2(p.x - h.p.x, p.z - h.p.z))      # who stands behind him he does not look at, though the eye behind his back sees them
	var asks: Variant = UI.it.hud.hint
	var E: bool = asks is Dictionary and asks.get("who") == q
	if E and q is Pets.Pet: return      # what E does has its name in it already
	if not E and (off > (LOSES if has else CONE) or before < (-0.9 if has else -0.4) or d > (GOES if has else COMES)): return
	if _nobody(q): return
	_cands.append({"who": q, "d": d, "s": -9.0 if E and asks.label == "Talk" else off / CONE + maxf(0.0, d - 1.5) * 0.14 - (0.25 if has else 0.0)})

## Neither a name nor anything he is called by.
static func _nobody(q: Object) -> bool: return q is Folk.Soul and q.n == "" or q is RaidFolk and q.who == "" and not q.priest

## There is something else to see to than who somebody is.
static func busy() -> bool:
	if Play.S.aboard or Fight.sneaking() or Builder.on or Arena.here or Grounds.on() or UI.fading != null or Main.it.hero.down or Rest.lies(): return true
	if Rite.on() or Rite.quiet() or Ch1.riting() or Supper.on(): return true
	if Main.it.hands.aim or Fight.aiming() or Fight.drawing() > 0.0: return true
	if Raid.here != "" and Raid.threat(): return true
	return Fellow.crew.any(func(f: Fellow) -> bool: return f.foe != null)

static func at(q: Object) -> Vector3: return q.b.p if q is RaidMen else Vector3(q.x, q.y, q.z)
## Whether he is there still: a fellow outlives his body for as long as his name stands over him (he stayed behind, or went aboard).
static func lives(q: Variant) -> bool: return is_instance_valid(q) and (not q is Wits or is_instance_valid(q.b))
static func figure(q: Object) -> Fig: return q.b.fig if q is RaidMen or q is Fellow else q.fig

# ---------------------------------------------------------------- what they are called

## {name, calling}: what stands over them. A name he has not been told is left out.
static func called(q: Object) -> Dictionary:
	if q is Folk.Soul: return _soul(q)
	if q is Butcher: return {"name": Crafts.name_("butcher") if Play.S.did.has("talk:butcher:meet") else "", "calling": HirdHome.lives[HirdHome.BUTCHER].words if HirdHome.lives.has(HirdHome.BUTCHER) and HirdHome.lives[HirdHome.BUTCHER].words else word(["butcher"])}
	if q is Smith: return {"name": "Arnor", "calling": word(["smith"])} if Play.S.did.has("talk:arnor:meet") else {"name": "", "calling": word(["smith"])}
	if q is Fellow: return {"name": q.name_, "calling": _doing(q.get("doing")) if q.get("doing") else word(["fellow." + q.id, "fellow"])}
	if q is RaidFolk: return {"name": _name_of(q.who), "calling": word(["priest"]) if q.priest else ""}
	if q is RaidMen: return {"name": q.b.K.n, "calling": word(["captain"])} if q.b.k == "captain" and q.b.K.n != Beasts.KIND.captain.n else {"name": "", "calling": word(["captain" if q.b.k == "captain" else "guard"])}
	if q is Pets.Pet: return {"name": q.name_, "calling": ""}
	var c: Dictionary = q.called() if q.has_method("called") else {}
	return {"name": "" if c.get("unknown", false) and not knows(str(c.get("id", c.get("name", "")))) else str(c.get("name", "")), "calling": str(c.get("calling", ""))}

static func _soul(q: Folk.Soul) -> Dictionary:
	var id: String = q.more.get("id", "")
	if q.more.has("troll"):      # the tussar tell nobody their names before they have been spoken with
		id = q.more.troll
		return {"name": q.n if knows(id) else "", "calling": word([id])}
	var what: String = _doing(q.more.doing) if q.more.get("doing") else word([id, q.n, q.role + ".woman" if q.woman else "", q.role], q.role)
	var own: String = q.more.get("calling", "")      # as the wayside's have it (text/life.json): "Woman by the fire", small once her name stands over it
	if own and not q.more.get("doing"): what = own if own.get_slice(" ", 0).ends_with("'s") else own.left(1).to_lower() + own.substr(1)      # "Aage's girl": a name keeps its capital
	return {"name": "" if q.more.get("unknown", false) and not knows(id if id else q.n) else q.n, "calling": what}

static func _doing(s: Variant) -> String: return str(s)

## A calling as folk say it: the first of these there is one for in text/ui.json ("calling.*"), else the role's own word.
static func word(keys: Array, other := "") -> String:
	var U := Text.file("ui")
	for k: String in keys: if U.has("calling." + k): return U["calling." + k]
	return other

static func _name_of(id: String) -> String:
	if id: for q: Dictionary in Text.file("waters").get("people", []): if q.id == id: return q.name
	return ""

## Whether he has talked with this one, now or in an older save.
static func knows(id: String) -> bool:
	var D: Dictionary = Play.S.did
	if D.has("knows:" + id) or D.has("met:" + id) or D.has("spoke:" + id): return true
	var from := "talk:" + id + ":"
	return D.keys().any(func(k: String) -> bool: return k.begins_with(from))

## They talk: from now on he knows what they are called.
static func _heard() -> void:
	var q: Variant = Play.talk.get("q")
	if not q is Object or q is Smith or q is Fellow: return
	var id := ""
	if q is Folk.Soul:
		if q.more.get("unknown", false): id = q.more.get("id", q.n)
	elif q.has_method("called"):
		var c: Dictionary = q.called()
		if c.get("unknown", false): id = str(c.get("id", c.get("name", "")))
	if id and not Play.S.did.has("knows:" + id): Play.S.did["knows:" + id] = 1

# ---------------------------------------------------------------- whether they are seen

## Of who could have a name one is looked at a frame, each four times a second.
func _see() -> void:
	var worst: Variant = null
	var old := 0.25
	for c: Dictionary in _cands:
		var s: Variant = _sight.get(c.who.get_instance_id())
		var age: float = 1e9 if s == null else _clock - s[1]
		if age > old:
			old = age
			worst = c
	if worst == null: return
	if _sight.size() > 40: _sight.clear()
	_sight[worst.who.get_instance_id()] = [_seen(worst.who), _clock]

func _is_seen(q: Object) -> bool:
	var s: Variant = _sight.get(q.get_instance_id())
	return s != null and s[0]

## From the eye to their head nothing stands between; and who is under a roof he is not under has no wall between them and him either, for the eye sees in over walls as he does not.
static func _seen(q: Object) -> bool:
	var eye: Vector3 = Main.it.cam.global_position
	var p := at(q)
	var f := figure(q)
	var head := p + Vector3(0, 1.6, 0)
	if f and f.S.at.has("Head"): head = f.bone("Head").origin + Vector3(0, 0.12, 0)
	if _blocked(eye, head): return false
	var h: Vector3 = Main.it.hero.p
	if _roof(p) == _roof(h) and Houses.room_at(p.x, p.z) == Houses.room_at(h.x, h.z): return true
	return not _blocked(h + Vector3(0, 1.6, 0), head)

static func _roof(p: Vector3) -> bool: return Build.ceiling(p.x, p.z, p.y) < 1e8 or Houses.roof_over(p.x, p.z, p.y) < 1e8

static func _blocked(a: Vector3, b: Vector3) -> bool:
	var A := Vector2(a.x, a.z)
	var B := Vector2(b.x, b.z)
	var had := {}
	var n := maxi(1, ceili(A.distance_to(B) / 5.0))
	for i in n + 1:
		var c := A.lerp(B, float(i) / n)
		for w: Array in Things.walls_near(c.x, c.y):
			if had.has(w): continue
			had[w] = true
			if w.size() > 7 and w[7] is float and w[7] == 2.0: continue      # a fence of rails
			var x: Variant = Geometry2D.segment_intersects_segment(A, B, Vector2(w[0], w[1]), Vector2(w[2], w[3]))
			if x == null: continue
			var y := lerpf(a.y, b.y, A.distance_to(x) / maxf(0.01, A.distance_to(B)))
			if y < w[5] and (w.size() < 7 or y > w[6]): return true
	return false

# ---------------------------------------------------------------- how it comes and goes

func _of(q: Object) -> Tag:
	for t: Tag in tags: if t.who == q: return t
	return null

func tick(dt: float, there: bool) -> void:
	_clock += dt
	if Play.talk != null: _heard()
	visible = there
	_look_t -= dt
	if _look_t <= 0.0:
		_look_t = 0.1
		if there and Play.talk == null:
			_look()
			for t: Tag in tags: if t.on and lives(t.who): _tell(t)
		else:
			_cands = []
			_off = true
	elif not there or Play.talk != null or Fight.sneaking():
		_cands = []
		_off = true
	if _cands: _see()
	_choose(dt)
	for t: Tag in tags:
		if not lives(t.who):
			t.a = 0.0
			t.on = false
			continue
		t.a = move_toward(t.a, 1.0 if t.on else 0.0, dt / IN if t.on else dt / OUT * t.quick)
	for i in range(tags.size() - 1, -1, -1):
		if tags[i].on or tags[i].a > 0.0: continue
		tags[i].letters.queue_free()
		tags.remove_at(i)
	if there and tags.size(): _place(dt)
	shown = []
	for t: Tag in tags:
		var a := smoothstep(0.0, 1.0, t.a) * t.strong * t.room if there else 0.0
		t.letters.visible = a > 0.01 and t.r.size.x > 0.0
		if not t.letters.visible: continue
		t.letters.fade(a)
		t.letters.position = t.r.position
		shown.append({"who": t.who, "name": t.name_, "calling": t.calling, "r": t.r, "a": a, "d": t.d, "on": t.on})

func _choose(dt: float) -> void:
	var want: Array = []
	var most := CROWD if UI.choices.names == "near" else 1
	for c: Dictionary in _cands:
		if want.size() < most and lives(c.who) and _is_seen(c.who): want.append(c)
	if most == 1:
		var first: Object = want[0].who if want else null
		if first != _next:
			_next = first
			_next_t = 0.0
		_next_t += dt * clampf(remap(Main.it.hero.speed, 4.0, 5.4, 0.7, 0.0), 0.0, 1.0)      # at a run it takes longer, and at a sprint he has no eyes for who they are
		var t := _of(first) if first else null
		if first and not (t and t.on) and _next_t < WAITS:      # the one before keeps it until the new one has been looked at that long
			want = []
			for c: Dictionary in _cands:
				var o := _of(c.who) if lives(c.who) else null
				if o and o.on and _is_seen(c.who): want = [c]
	for t: Tag in tags:
		var c: Variant = null
		for q: Dictionary in want: if q.who == t.who: c = q
		if t.on and c == null: t.quick = 3.0 if _off else 1.0
		t.on = c != null
		if c: t.d = c.d
	for c: Dictionary in want:
		if _of(c.who): continue
		var t := Tag.new()
		t.who = c.who
		t.d = c.d
		t.on = true
		t.letters = Letters.new()
		add_child(t.letters)
		_tell(t)
		tags.append(t)
	if tags.size() > 1: tags.sort_custom(func(a: Tag, b: Tag) -> bool: return a.on and not b.on or a.on == b.on and a.d < b.d)

## What stands over them now: asked again as often as he looks about, for he may learn a name, and they may begin something else.
func _tell(t: Tag) -> void:
	var c := called(t.who)
	if t.size != Vector2.ZERO and c.name == t.name_ and c.calling == t.calling: return
	t.name_ = c.name
	t.calling = c.calling
	t.size = measure(t.name_, t.calling)
	t.letters.say(t.name_, t.calling, t.size)

# ---------------------------------------------------------------- where it stands

const EASE := 11.0

## Where each stands now: over the crown of the head, and up out of the way of what is there already.
func _place(dt: float) -> void:
	var hud: Hud = UI.it.hud
	var cam: Camera3D = Main.it.cam
	_held_due -= dt
	if _held_due <= 0.0:
		_held_due = 0.06
		_stands = _held(hud)
	var held := _stands.duplicate()
	var h: Hero = Main.it.hero
	var him: Variant = hud._taken(h.p, 1.75) if h.fig.visible else null
	if him: held.append((him as Rect2).grow_individual(-8, 0, -8, 0))
	var E: Variant = hud.hint if hud.hint is Dictionary and hud.hint.has("x") and hud._whose != "" else null
	var asks: Object = E.who if E and E.label == "Talk" and hud._low < 0.5 else null
	var other := hud.stood.grow(3.0) if E and asks == null else Rect2()      # what E would do with something else: on it a name would seem to belong to it, so there is none
	var stood: Array[Rect2] = []
	for t: Tag in tags:
		if not lives(t.who): continue
		_head(t, dt)
		var to := lerpf(1.0, 0.5, clampf((t.d - FULL) / (COMES - FULL), 0.0, 1.0))
		t.strong = to if t.new_ else lerpf(t.strong, to, 1.0 - exp(-6.0 * dt))
		var p := at(t.who) + t.head
		if cam.is_position_behind(p):
			t.room = 0.0
			t.r = Rect2()
			continue
		var s := cam.unproject_position(p) - Vector2(0, 6)
		var r := Rect2(s - Vector2(t.size.x / 2.0, t.size.y), t.size)
		var up := 0.0
		# what E would do comes between the two as he steps up to them: it goes up for it on the way there, not when it springs up
		if t.d < 3.05 and (t.who is Folk.Soul or t.who is Smith or t.who is Fellow):
			var over: Variant = hud.seen(at(t.who) + Vector3(0, (1.5 if t.who.at == "fire" else 2.05) if t.who is Smith else 1.35 if t.who.sits else 2.0, 0))
			if over != null and Rect2(over.x - 50.0, over.y - 23.0, 100.0, 46.0).intersects(r): up = maxf(0.0, s.y - (over.y - 24.0)) * (1.0 - smoothstep(2.55, 3.05, t.d))
		var clear := false
		for turn in 4:
			var hit := false
			for o: Rect2 in held + stood:
				var now := Rect2(r.position - Vector2(0, up), r.size)
				if o.intersects(now):
					hit = true
					up += now.end.y - o.position.y + 3.0
			if not hit:
				clear = true
				break
		if him and s.x > him.position.x - 8.0 and s.x < him.end.x + 8.0 and s.y - him.position.y > HIDES: clear = false
		if other.size.x > 0.0 and (Rect2(r.position - Vector2(0, up), r.size + Vector2(0, up)).intersects(other)): clear = false
		if up > MOST:
			up = MOST
			clear = false
		t.up = up if t.new_ else lerpf(t.up, up, 1.0 - exp(-EASE * dt))
		r.position.y -= t.up
		# with the prompt over them the two are one thing: the name lies on it, wherever it has found its place, and goes with it
		var theirs := asks == t.who
		t.by = float(theirs) if t.new_ else move_toward(t.by, float(theirs), dt / 0.25)
		if theirs:
			var q: Variant = hud.seen(Vector3(E.x, E.y, E.z))
			if q != null: t.prompt = q + hud._off + Vector2(0, -21.0) - s
			clear = true
		if t.by > 0.0: r.position = r.position.lerp(s + t.prompt - Vector2(t.size.x / 2.0, t.size.y), smoothstep(0.0, 1.0, t.by))
		if r.position.y < 10.0: r.position.y = minf(10.0, r.position.y + 26.0)      # close by a tall one it may come down a little from the edge
		if r.position.y < 0.0 or r.position.x < 10.0 or r.end.x > size.x - 10.0 or r.end.y > size.y - 110.0: clear = false
		t.room = (1.0 if clear else 0.0) if t.new_ else move_toward(t.room, 1.0 if clear else 0.0, dt * 6.0)
		t.r = r
		if t.on: stood.append(r.grow_individual(4, 2, 4, 2))
		t.new_ = false

## How much it takes up.
static func measure(name_: String, calling: String) -> Vector2:
	if name_ == "": return Vector2(UiLook.wide(alone(calling), UNDER + 2, UiLook.bold_italic) + 6.0, 20.0)
	return Vector2(maxf(UiLook.wide(name_, NAME, UiLook.bold), UiLook.wide(calling, UNDER, UiLook.italic) if calling else 0.0) + 6.0, 39.0 if calling else 22.0)

static func alone(calling: String) -> String: return calling.left(1).to_upper() + calling.substr(1)

## The crown of the head, wherever they have it: who sits, bends, or is a troll. It follows softly, for a name that nods with every step is not read.
func _head(t: Tag, dt: float) -> void:
	t.due -= dt
	if t.due <= 0.0:
		t.due = 0.05
		t.to = Vector3(0, 1.95, 0)
		var f := figure(t.who)
		if t.who is Pets.Pet: t.to.y = 0.95 if t.who.kind == "dog" else 0.55
		elif f and is_instance_valid(f) and f.S.at.has("Head"):
			if t.new_:
				var rest: float = f.sk.get_bone_global_rest(f.S.at.Head).origin.y * f.global_basis.get_scale().y
				t.crown = 0.31 * clampf(rest / 1.5, 0.7, 3.0)
			t.to = f.bone("Head").origin - at(t.who) + Vector3(0, t.crown, 0)
	t.head = t.to if t.new_ else t.head.lerp(t.to, 1.0 - exp(-7.0 * dt))

var _held_due := 0.0
var _stands: Array[Rect2] = []

## What stands on the glass already and does not move for a name; himself and the prompt are asked for every frame, for they move.
func _held(hud: Hud) -> Array[Rect2]:
	var o: Array[Rect2] = []
	o.append_array(hud.held)
	o.append_array(hud.foe_bars)
	for q: Dictionary in UiNumbers.shown: o.append(q.r)
	if hud.vitals.visible: o.append(Rect2(hud.vitals.position, hud.vitals.size))
	if hud.mini.visible: o.append(Rect2(size.x - 280.0, 0, 280.0, 300.0))
	if hud.tracker.visible: o.append(Rect2(size.x - UiTracker.W - 24.0, UiTracker.TOP, UiTracker.W + 24.0, UiTracker.high))
	if UI.cards: o.append(Rect2(size.x / 2.0 - 340.0, 165.0, 680.0, 127.0 if UI.cards[0].x else 84.0))
	if UI.quest_news: o.append(Rect2(size.x / 2.0 - 300.0, 20.0, 600.0, 130.0))
	return o

## How far the ! or ? of this one goes up, whose foot stands at y, so that it is over the name and not in it.
func raises(q: Variant, y: float) -> float:
	if not q is Object: return 0.0
	var t := _of(q)
	if t == null or t.r.size.x <= 0.0: return 0.0
	return maxf(0.0, y - t.r.position.y + 3.0) * smoothstep(0.0, 1.0, t.a) * t.room
