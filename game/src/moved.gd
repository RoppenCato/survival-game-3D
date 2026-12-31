class_name Moved
## A thing that stands is taken up and set down again somewhere else, and costs nothing (G while he builds). It comes along as it is: its form, its turn, its number and so its shade, what hangs on its pegs, what
## stands on a table, what hangs on a wall, and what lies in a chest. A click sets it down; G or Esc, or anything else he takes in hand, puts it back exactly where it was. Whatever something else rests on stays.
## Nothing can be lost on the way: what is in hand is still in the save, at its old place (Build.save), until it stands at the new; the building ended in any way (B, death, a boat, a bed) puts it back.
##
## Main calls: Moved.on(), Moved.why_not(piece), Moved.take_up(piece), Moved.set_down(ghost) -> why not, Moved.put_back(), Moved.undo(deed). Read: Moved.rows, Moved.along (what is drawn beside the ghost).

static var rows: Array = []              ## what he has in hand: [[its number, its row as a save has it]], the piece itself first, then what goes along with it
static var along: Array = []             ## how that is drawn: [its shape, its place from the piece]
static var v := 0                        ## which of its kind's looks
static var stood := {}                   ## what is another while it is gone, by its number: its row as it was. (A wall or a post that a roof had cut is whole again without it.) The save has it so, and so it is again when the piece is back.
static var _from := Transform3D.IDENTITY
static var _keys: Array = []             ## under which names the others keep what is theirs: a chest what lies in it, a hearth what hangs over it, a bed that he slept there last
static var _before := {}                 ## what he had in hand before

static func on() -> bool: return not rows.is_empty()

static func start() -> void:
	rows = []
	along = []
	stood = {}
	_keys = []
	_before = {}
	Decor.only = []

## Why it stays where it is; "": he can take it up.
static func why_not(p: Build.Piece) -> String:
	if Play.his(p.d): return Why.theirs("their_roof", "Arnor")
	if p.k in Shipyard.YARDS and Fleet.at_yard(p): return Why.say("way", "ship")
	if p.k == "altarO" and (Play.S.c1.has("own") or Runes.riting()) or p.k == "butch" and Builder._beast_on(p): return Why.say("way", "beast")
	if p.k.begins_with("claim"): return Why.say("stays")
	var L := Build.hung_on(p)
	var on := L.filter(func(q: Build.Piece) -> bool: return not _goes_along(q, p, L))
	return Why.say("rests", "", on) if on else ""

## What stands on a table goes with the table, what hangs on a wall with the wall; a prop and what climbs from the earth do not.
static func _goes_along(q: Build.Piece, p: Build.Piece, L: Array[Build.Piece]) -> bool:
	if q.K.thing != "":
		for t: Build.Piece in [p] + L: if t != q and t.k in Build.SHELVES and Build._stands_on(q, t): return true
		return false
	return p.K.fam in ["W", "G"] and (q.K.fam == "U" or q.k in Build.HUNG or q.k in ["hung", "hood"] or Decor.how(q.k) in ["wall", "door", "window"])

static func take_up(p: Build.Piece) -> void:
	var more := Build.hung_on(p)
	more.sort_custom(func(a: Build.Piece, b: Build.Piece) -> bool: return a.y < b.y)
	var L: Array[Build.Piece] = [p]
	L.append_array(more)
	_before = {"k": Builder.k, "part": Builder.part, "slot": Builder.slot, "free": Builder.freely, "looks": Looks.chosen.duplicate(true), "chosen": Decor.chosen.duplicate(true), "latest": Decor.latest.duplicate(true)}
	rows = L.map(func(q: Build.Piece) -> Array: return [q.id, Build.row(q)])
	_keys = L.map(_key)
	along = more.map(func(q: Build.Piece) -> Array: return [q.mesh if q.mesh != null else Build.mesh_of(q), p.X.affine_inverse() * q.face() * Fit.stretch(q.K)])
	_from = p.X
	v = p.v
	Builder._anew()
	Builder.k = "rake" if p.k == "rakeL" else Decor.tile_of(p.k)
	Builder.part = Sorts.part_of(p.base if p.base != null else p.K0.cut) if not Skirts.knows(p.k) else Sorts.WHOLE      # a panel is as long as what it is at
	Builder.slot = -1
	Builder.freely = Builder.freely or p.loose      # what he had laid freely is laid freely again
	if p.loose: Builder.turned = p.a
	Builder.out = p.out * Builder._away(p.X)
	Looks.like(p)
	Decor.only = [p.k, maxi(p.v, 0)] if Decor.has(Builder.k) else []
	if p.K.thing != "" and not p.k in Decor.FILLS: Builder.turned = p.a      # what fills a wall turns to it by itself
	var was := {}
	for q in L: for t in Build.near(q.x, q.z, 4.4): if not t in L: was[t] = Build.row(t)
	L.reverse()
	for q in L: Build.take(q)
	for t: Build.Piece in was: if Build.row(t) != was[t]: stood[t.id] = was[t]

## The ghost has the look of what he took up.
static func dress(g: Snap.Ghost) -> void:
	if Decor.has(Builder.k) or not Looks.has(g.k) and not Timbers.knows(g.k): g.v = v

## His hand as it was before.
static func _let_go() -> void:
	rows = []
	along = []
	stood = {}
	_keys = []
	Decor.only = []
	Builder._anew()
	Looks.chosen = _before.looks
	Decor.chosen = _before.chosen
	Decor.latest = _before.latest
	Decor.turns += 1
	var still := Builder.may(_before.k)
	Builder.k = _before.k if still else "bench"
	Builder.part = _before.part if still else Sorts.WHOLE
	Builder.slot = _before.slot if still else -1
	Builder.freely = _before.free
	_before = {}

## Back where it was, exactly as it was.
static func put_back() -> void:
	if not on(): return
	var L := rows
	var K := _keys
	var S := stood
	_let_go()
	_back(L, K)
	Build.as_it_was(S)

static func _back(L: Array, K: Array) -> void:
	Build.put_back(L)
	for i in L.size(): _follow(K[i], Build.of({"id": L[i][0]}))

## Set down where the ghost is, with all that goes along. Gives why not, or "": then it stands, and nothing else has changed.
static func set_down(g: Snap.Ghost) -> String:
	var was := rows
	var keys := _keys
	var to := Transform3D(Basis(Vector3.UP, g.a), g.at()) * _from.affine_inverse()
	var laid: Array[Build.Piece] = []
	rows = []      # it stands in one place at a time
	for i in was.size():
		var r: Array = was[i][1].duplicate()
		var X := to * Transform3D(Basis(Vector3.UP, r[4]), Vector3(r[1], r[2], r[3]))
		var at := g.at() if i == 0 else X.origin
		r[1] = snappedf(at.x, 0.001)
		r[2] = snappedf(at.y, 0.001)
		r[3] = snappedf(at.z, 0.001)
		r[4] = snappedf(g.a if i == 0 else X.basis.get_euler().y, 0.0001)
		if i == 0:
			r[5] = int(r[5]) & 1 | (Build.LOOSE if g.loose else 0)
			r[6] = g.cut.row() if g.cut != null else 0
			r[7] = g.v + (Build.ROUND if Timbers.knows(g.k) and Build.KIND[g.k].fam == "B" else 0)
			if r.size() > 8: r[8] = g.out
			elif g.out: r.append(g.out)
			if r.size() > 10: r.resize(10)      # what it was under another roof is nothing here
		var no := _no_room(r) if i else ""
		var p: Build.Piece = Build.stand(was[i][0], r) if no == "" else null
		if p == null:
			laid.reverse()
			for q in laid: Build.take(q)
			rows = was
			if no == "": return Why.say("holds")
			Why.who = Why.who.filter(func(q: Variant) -> bool: return not q is Build.Piece or Build.of(q) != null)      # not what he has in hand itself
			return no
		laid.append(p)
	var by := stood
	_let_go()
	for i in laid.size(): _follow(keys[i], laid[i])
	Builder._note({"moved": was, "keys": laid.map(_key), "was": keys, "stood": by})
	return ""

## Why what goes along has no place there; "": it has.
static func _no_room(r: Array) -> String:
	var q := Build.make(r[0], r[1], r[2], r[3], r[4])
	q.v = int(r[7])
	if q.K.thing != "":
		var on := Build.in_thing(q)
		return Why.way(on) if on != null else ""
	if q.k in Build.HUNG: return ""
	if q.K.fam == "U": return Skirts.no_room(q)
	var R := Build.near(q.x, q.z, 4.4)
	if q.k == "hung" or Decor.how(q.k) == "wall": return "" if Faces._fits(q.k, q.v, q.at, q.a, Faces._plane(q.X, R), R) == 0 else Faces.refused
	var g := Snap._ghost(q.k, q.at, q.a, 0.0)
	g.v = q.v
	return Faces._look_for_room(g, R)

## Z: it goes back to where he took it up. False: it is gone since, and there is nothing to undo.
static func undo(d: Dictionary) -> bool:
	var p := Build.of({"id": d.moved[0][0]})
	if p == null or why_not(p) != "": return false
	var L := []
	var was := []
	var gone: Array[Build.Piece] = []
	for i in d.moved.size():
		var q := Build.of({"id": d.moved[i][0]})
		if q == null: continue
		gone.append(q)
		L.append(d.moved[i])
		was.append(d.keys[i])
	for q in Build.hung_on(p): if not gone.has(q): return false      # something has come to stand on it since
	gone.reverse()
	for q in gone: Build.take(q)
	_back(L, was)
	Build.as_it_was(d.stood)
	return true

static func _key(p: Build.Piece) -> String:
	if p.k == "chest": return Play.chest_id(p.d)
	if p.k in Hearths.HOT: return Build.fire_id(p)
	if p.k in Build.BEDS and Play.S.get("bed") is Dictionary and Vector2(Play.S.bed.x - p.x, Play.S.bed.z - p.z).length() < 0.3: return "his"
	return ""

## What lies in a chest, hangs over a fire, and where he wakes go with the thing.
static func _follow(key: String, p: Build.Piece) -> void:
	if p == null or key == "": return
	if key == "his":
		Play.S.bed = {"x": p.x, "y": p.y, "z": p.z}
		return
	var now := _key(p)
	var of: Dictionary = Play.S.chest if p.k == "chest" else Play.S.cook
	if now == key or not of.has(key): return
	of[now] = of[key]
	of.erase(key)
