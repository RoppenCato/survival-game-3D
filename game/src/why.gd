class_name Why
extends RefCounted
## Why a piece will not stand where he looks, in a few plain words, and what is in its way (Angus, GD, 2026-12-31: number 28 of docs/testing/builds.md; the words and the numbers are mine, Walter's).
## There are ten reasons and no more, each one line under forty letters in game/text/ui.json ("why.", with what fits into it as "what."): something is in the way, there is one there already, it would go past the wall's end,
## nothing holds it up, it needs something else (a wall, the ground, the open sky), too far down to the ground, that is their ground, too steep, the water is too deep, not enough of something. Beside them what will not be taken up or pushed.
## Whoever refuses a piece gives the reason with say, way or theirs, and that leaves in `who` what is in the way; Ghosts draws a warm rim round it. Nothing is looked for while his look moves on: only where
## the piece has rested for a moment, or he has pressed (of).
##
## Main calls: Why.say(reason, what, who), Why.way(who), Why.theirs(what, place), Why.of(ghost, now), Why.short(price). Read: Why.who.

const REST := 0.12         ## the piece has stood so long in one place before it is asked what has its room there

static var who: Array = []              ## what is in the way: a Build.Piece, a Bed.Lump, or [a shape, where it stands] for a part of a piece

static var _said := {}
static var _here := []
static var _since := 0.0
static var _looked := false
static var _found: Variant = null

static func say(id: String, what := "", who_: Array = []) -> String:
	who = who_
	var key := id + " " + what
	if not _said.has(key):
		var T := Text.file("ui")
		_said[key] = str(T.get("why." + id, id)).format({"what": T.get("what." + what, what)})
	return _said[key]

## That is in its way.
static func way(q: Variant) -> String: return say("way", name_of(q), [q] if q != null else [])

## A part of a piece is: the beam's end under some eaves, the round post before a wall.
static func part(what: String, shape: Mesh, X: Transform3D) -> String: return say("way", what, [[shape, X]])

## The ground is somebody's.
static func theirs(what: String, place: String) -> String:
	var key := what + "|" + place
	if not _said.has(key): _said[key] = str(Text.file("ui").get("what." + what, "{place}")).format({"place": place.replace("The ", "the ")})
	return say("theirs", _said[key])

## What it costs and he is short of: the one he lacks most of. The price over the six shows the others.
static func short(c: Dictionary) -> String:
	var it := ""
	var n := 0
	for q: String in c:
		var less := int(c[q]) - Play.count(q)
		if less > n:
			n = less
			it = q
	if it == "": return ""
	var called := str(Play.ITEM[it].n)
	who = []
	return str(Text.file("ui").get("why.cost", "cost")).format({"what": called.left(1).to_lower() + called.substr(1), "n": n})

## What a thing is called when it is in the way. Always one, so that the line is right.
static func name_of(q: Variant) -> String:
	if q is Bed.Lump:
		if Things.kinds.has(q.name): return "tree" if Things.kinds[q.name].tree else "rock" if Things.kinds[q.name].mat == "rock" else "stands"
		return "stands"
	if not q is Build.Piece: return "some"
	if q.K.fam == "N" or q.k in Build.HUNG: return "hangs"
	if q.k == "gate": return "gate"
	if q.K.leaf: return "door"
	if q.k == "window": return "window"
	if q.k in Build.BEDS: return "bed"
	return {"W": "wall", "G": "wall", "U": "wall", "E": "fence", "P": "post", "B": "beam", "K": "beam", "F": "floor", "f": "floor", "S": "stair", "R": "roof", "r": "roof", "H": "roof", "V": "roof", "I": "roof"}.get(q.K.fam, "stands")

static func hangs() -> bool: return who.size() > 0 and who[0] is Build.Piece and name_of(who[0]) == "hangs"

## Why a piece that nothing special is said of will not stand where the ghost is. now: he has pressed, and is told at once.
static func of(g: Snap.Ghost, now := false) -> String:
	if g.block != null: return way(g.block)
	var K: Build.Kind = Build.KIND[g.k]
	if not g.taken: return say("needs", "a_wall") if g.k in Build.HUNG else say("needs", "a_floor") if K.thing != "" else say("holds")
	var here := [g.k, g.at().snapped(Vector3.ONE * 0.05), snappedf(g.a, 0.05), Build.version]
	if here != _here:
		_here = here
		_since = Builder._clock
		_looked = false
		_found = null
	if not _looked and (now or Builder._clock - _since > REST):
		_looked = true
		_found = fills(g)
	return say("same", "", [_found]) if _found != null and _alike(K, _found.K) and _found.at.distance_squared_to(g.at()) < 0.12 else way(_found)

static func _alike(K: Build.Kind, L: Build.Kind) -> bool: return K.fam == L.fam and (K.fam != "" or K.k == L.k)

## What has the room there that the piece in his hand would need: the piece of its own sort in its very place, or else the one that most of it would stand in.
static func fills(g: Snap.Ghost) -> Build.Piece:
	var K: Build.Kind = Build.KIND[g.k]
	var R := Build.near(g.x, g.z, 3.6)
	for q in R: if g.k in Build.HUNG and q.k == g.k and q.at.distance_to(g.at()) < 0.34: return q
	var one := Snap.there(K, g.at(), g.a, R)
	if one != null: return one
	var X := Transform3D(Basis(Vector3.UP, g.a), g.at())
	var best: Build.Piece = null
	var most := 0
	for q in R:
		if q.K.fam in ["N", "K"] or q.k in Build.HUNG or q.K.thing != "": continue
		var n := 0
		for i in K.box_half.size():
			var b := X * K.box_inv[i].affine_inverse()
			var h := K.box_half[i]
			for x in 9: for y in 5: if Build._by(q, b * Vector3(h.x * (x / 4.0 - 1.0), h.y * (y / 2.0 - 1.0), 0), 0.03): n += 1
		if q.K.fam == K.fam: n += 1      # of two it is the one of its own sort, which it may not go through
		if n > most + (1 if q.K.fam != K.fam else 0):
			most = n
			best = q
	return best

## The roof nearest over a place: what a tall thing or a wall pushed out comes up against.
static func roof(at: Vector3, R: Array[Build.Piece]) -> Build.Piece:
	var best: Build.Piece = null
	var m := 1e9
	for q in R:
		var d := Vector2(q.x - at.x, q.z - at.z).length()
		if q.K.fam in ["R", "r", "H", "V", "I"] and q.y > at.y - 0.5 and d < m:
			m = d
			best = q
	return best

## What stands at a place in the world as Things has it: [x, z, how far it reaches ..].
static func lump(t: Array) -> Variant:
	for s: Bed.Lump in Bed.bodies(t[0], t[1]): if s.x == t[0] and s.z == t[1]: return s
	return null
