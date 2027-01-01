class_name Rested
extends RefCounted
## Rested, the one buff of a home (Robin, 2027-01-01: "Rested buff is a great idea, and like you said, one for each cathegory. Maybe just decorations?"). A bed under a roof by a burning fire gives it: slept in till morning, a night waited
## for, or a while of rest. Food sets how much he has, this how fast it comes back, in a fight as well: never more health or breath. Each kind of decoration where he sleeps makes it last longer, one of each counts and a heap of
## one kind no more than one. The kinds are the tiles he knows from the building board (decor.gd); his carved bed and Thorgunna's keys are one thing more each. The numbers are mine.
##
## In the save: Play.S.buffs["rested"] = {"wind", "mend" (what they do: meals.gd), "t", "long", "has": the kinds that were there, "at": "" or "warmhall"}.

const DOES := {"wind": 0.30, "mend": 3}      ## breath comes back so much faster; health in 5 seconds, whether he fights or not
const LONG := 720.0          ## a bed, a roof and a fire
const MORE := 120.0          ## and for each thing more
const LIES := 8.0            ## seconds of rest until it is in him
const FAR := 9.0             ## no farther from the bed than this: a hall is one room, a whole street is not
const FIRE := 4.2            ## a fire so near with nothing between warms him though it burns before the roof: a camp's
const KINDS := ["light", "rug", "hanging", "wall", "shelf", "beam", "bench", "flowers", "trophy"]
const WORDS := {"light": "a light", "rug": "a rug", "hanging": "a hanging", "wall": "something on the wall", "shelf": "a shelf", "beam": "something under a beam", "bench": "a wall bench", "flowers": "flowers", "trophy": "a trophy",
	"carved": "a carved bed", "keys": "Thorgunna's keys"}
const OF := {"lampW": "light", "mat": "rug", "weave": "hanging", "hung": "wall", "shelfP": "shelf", "onions": "beam", "benchW": "bench", "tubA": "flowers"}      ## by the tile
const TROPHIES := ["pikeW", "bearRug"]      ## and a pair of antlers
const LAID := ["dishA", "dishB"]            ## a table laid is not a shelf

static var _by := {}         ## what was found round a bed while nothing has been laid or taken
static var _by_for := -1
static var _told := {}       ## bed -> the kinds he has been told of, or found there
static var _seen := -1

static func start() -> void:
	_by = {}
	_by_for = -1
	_told = {}
	_seen = -1

static func kind_of(k: String, v: int) -> String:
	if k in TROPHIES or k == "hung" and v == Faces.ANTLERS: return "trophy"
	return "" if k in LAID else OF.get(Decor.tile_of(k), "")

## "a light, a rug and flowers"
static func listed(L: Array) -> String:
	var w := L.map(func(k: String) -> String: return WORDS[k])
	return w[0] if w.size() == 1 else ", ".join(w.slice(0, -1)) + " and " + w[-1] if w else ""

# ---- what there is round a bed ----

## {fire: it burns there, has: [the kinds]}. Of a village's bed and of Arnor's only the fire is asked.
static func round_bed(b: Dictionary) -> Dictionary:
	if Village.beds.has(b) or Things.beds.has(b): return {"fire": _warm(b), "has": []}
	if _by_for != Build.version:
		_by = {}
		_by_for = Build.version
	var id := "%.1f %.1f %.1f" % [b.x, b.y, b.z]
	if not _by.has(id): _by[id] = _look(b)
	var o: Dictionary = _by[id].duplicate()
	o.fire = o.fire or _warm(b)
	o.has = o.has.duplicate()
	if b.get("k") == "bedC": o.has.append("carved")
	if Keeps.by(b): o.has.append("keys")
	return o

## A fire near by with nothing between, in a house not his own (the floor under him warms him as well) or before his shelter. Arnor's bed always: the steading's fire burns outside his door, and it is the first he has.
static func _warm(b: Dictionary) -> bool:
	if Things.beds.has(b): return true
	var his: bool = not Village.beds.has(b)
	for f: Dictionary in Play.fires():
		if f.y - b.y < 1.6 and f.y - b.y > (-1.6 if his else -4.5) and Vector2(f.x - b.x, f.z - b.z).length() < (FIRE if his else FAR) and not Houses.between(b.x, b.z, f.x, f.z, b.y): return true
	return false

const CELL := 0.5
const N := 40                ## so many squares a side round the bed
const OUT := 1.4             ## what has no roof so far out from a door is outside
const AIR := 1               ## under a roof,
const WALL := 2              ## a wall goes through it (one goes through a door that leads on),
const IN := 4                ## and he comes there from his bed

static func _at(b: Dictionary, x: float, z: float) -> int:
	var i := int((x - b.x) / CELL + N / 2.0)
	var j := int((z - b.z) / CELL + N / 2.0)
	return j * N + i if i > 0 and j > 0 and i < N - 1 and j < N - 1 else 0

## A door from room to room: one that leads out under the eaves ends his house.
static func _leads_on(q: Build.Piece, y: float) -> bool:
	if not q.k in ["door", "gate"]: return false
	for s: float in [-OUT, OUT]:
		var p := q.X * Vector3(0, 0, s)
		if Build.ceiling(p.x, p.z, y) > 1e8: return false
	return true

static func _look(b: Dictionary) -> Dictionary:
	var c := PackedByteArray()
	c.resize(N * N)
	var walls: Array[PackedVector2Array] = []
	var L := Build.near(b.x, b.z, N * CELL * 0.5)
	for q in L:
		var K := q.K
		if K.deck and q.y > b.y + 1.2 and K.fam != "S":      # as Hearths reckons a lit room
			var u := q.X.basis.x * 0.25
			var w := q.X.basis.z * 0.25
			var e := q.X * Vector3(K.ox - K.dx, 0, minf(K.dz0, K.dz1))
			for i in int(K.dx * 8.0) + 1: for j in int(absf(K.dz1 - K.dz0) * 4.0) + 1: c[_at(b, e.x + u.x * i + w.x * j, e.z + u.z * i + w.z * j)] |= AIR
		elif K.fam == "W" and q.k != "half" and not _leads_on(q, b.y) and q.y < b.y + 1.1 and q.y + K.s[2].y > b.y + 1.3:
			var F := q.face()
			var e := F * Vector3(q.K0.s[0].x, 0, 0)
			var t := F * Vector3(q.K0.s[1].x, 0, 0)
			walls.append(PackedVector2Array([Vector2(e.x, e.z), Vector2(t.x, t.z)]))
			for i in 17:
				var p := e.lerp(t, i / 16.0)
				c[_at(b, p.x, p.z)] |= WALL
	c[0] = WALL
	var go := PackedInt32Array([_at(b, b.x, b.z)])
	c[go[0]] = AIR | IN
	while go.size():
		var i := go[-1]
		go.resize(go.size() - 1)
		for k: int in [i - 1, i + 1, i - N, i + N]:
			if c[k] != AIR: continue
			c[k] |= IN
			go.append(k)
	var has := {}
	var fire := false
	for q in L:
		var hot: bool = q.k in Hearths.HOT
		var kind := kind_of(q.k, q.v)
		if not hot and (kind == "" or has.has(kind)) or Vector2(q.x - b.x, q.z - b.z).length() > FAR or q.y < b.y - 0.6: continue
		for o: Vector2 in _before(q):
			if not c[_at(b, o.x, o.y)] & IN or q.y > Build.ceiling(o.x, o.y, b.y) + 0.08: continue      # the storey over it is not his room
			if walls.any(func(w: PackedVector2Array) -> bool: return Geometry2D.segment_intersects_segment(Vector2(q.x, q.z) if q.K.fam != "N" else o, o, w[0], w[1]) != null): continue
			if hot: fire = true
			else: has[kind] = true
			break
	return {"fire": fire, "has": KINDS.filter(func(k: String) -> bool: return has.has(k))}

## The places it is seen from: before its wall, or round where it stands or hangs.
static func _before(q: Build.Piece) -> Array[Vector2]:
	var o: Array[Vector2] = []
	if Decor.how(q.k) != "under" and q.K.fam == "N":
		for far: float in [0.6, 0.9]:
			var p := q.X * Vector3(0, 0, far)
			o.append(Vector2(p.x, p.z))
		return o
	o.append(Vector2(q.x, q.z))
	for i in 8: o.append(Vector2(q.x, q.z) + Vector2.from_angle(i * TAU / 8.0) * 0.6)
	return o

# ---- how long, and in words ----

static func long(has: Array) -> float: return LONG + MORE * has.size()

static func minutes(s: float) -> String: return "%d minutes" % roundi(s / 60.0)

## Under the choices by a bed (Hud._rows).
static func sub(b: Dictionary) -> String:
	var r := round_bed(b)
	return "Rested for " + minutes(long(r.has)) if r.fire else "A fire near it would leave you Rested"

## What the card says besides its numbers: of the place he rested in, or the bed he lies in now.
static func lines(has: Array) -> Array:
	var o := []
	var yet := KINDS.filter(func(k: String) -> bool: return not k in has)
	if has: o.append("It lasts longer for %s." % listed(has))
	if yet: o.append("%s would make it last longer%s." % [UiLook.first_up(listed(yet)), " still" if has else ""])
	return o

## The card of the buff, as UiFacts.buff gives it; and of a bed he lies in, before it is in him.
static func card(has: Array, left := -1.0, at := "") -> Dictionary:
	var rows := Meals.rows(DOES).map(func(q: Array) -> Array: return [q[0], q[1], ""])
	rows.append(["Left", UiFacts.long(left), ""] if left >= 0.0 else ["Lasts", UiFacts.long(long(has)), ""])
	var o := {"name": "Rested", "sub": "You sat by the fire in the Warm Hall" if at == "warmhall" else "From a bed under a roof, by a fire", "rows": rows, "now": ""}
	if left < 0.0: o.still = true
	if at == "": o.lines = lines(has).reduce(func(l: Array, s: String) -> Array: return l + UiMini._broken(s, 340.0, 18, UiLook.medium).map(func(q: String) -> Array: return [q, UiLook.INK if has and l.is_empty() else UiLook.SOFT]), [])
	return o

# ---- it is in him ----

## He has slept, waited or rested in this bed. roofed: as Play._at_bed knows it.
static func from(b: Dictionary, roofed := true) -> void:
	var r := round_bed(b)
	if roofed and r.fire: give(long(r.has), r.has)

## What is left of a better rest stays.
static func give(secs: float, has := [], at := "") -> void:
	var was: Dictionary = Play.S.buffs.get("rested", {})
	if was.get("t", 0.0) < secs:
		Play.S.buffs["rested"] = DOES.merged({"t": secs, "long": secs, "has": has.duplicate(), "at": at})
		UI.note("Rested for " + minutes(secs))
	UI.dirty()

## An older save: the carved bed, the keys and the Warm Hall were buffs of their own, with health and breath in them.
static func read(S: Dictionary) -> void:
	for k: String in ["bedC", "thorgunnaKeys", "warmHall"]:
		if not S.buffs.has(k): continue
		var t := float(S.buffs[k].get("t", 0.0))
		S.buffs.erase(k)
		if t > float(S.buffs.get("rested", {}).get("t", 0.0)):
			S.buffs["rested"] = DOES.merged({"t": t, "long": maxf(t, LONG), "has": {"bedC": ["carved"], "thorgunnaKeys": ["keys"]}.get(k, []), "at": "warmhall" if k == "warmHall" else ""})

# ---- the first of a kind within reach of his bed ----

static func tick() -> void:
	if _seen == Build.version or Main.it.hero == null: return
	_seen = Build.version
	var p: Vector3 = Main.it.hero.p
	for b: Dictionary in Build.pieces:
		if not b.k in Build.BEDS or Vector2(b.x - p.x, b.z - p.z).length() > FAR + 8.0: continue
		var r := round_bed(b)
		var id := "%.1f %.1f %.1f" % [b.x, b.y, b.z]
		var old: Variant = _told.get(id)
		var new_: Array = r.has if old == null else r.has.filter(func(k: String) -> bool: return not k in old)
		_told[id] = r.has if old == null else old + new_
		if old != null and new_ and r.fire and Builder.on: UI.note("Rested lasts longer here: " + listed(new_))
