class_name Rows
## The button held after a piece is laid: he goes on building the way he looks (Robin, 2026-12-31: "if you hold mouse1 when building a wall for example, there are arrows on the sides, if you go against an arrow you keep
## building towards that direction, which is nice if you are continuesly making a long wall"). How, mine:
## Arrows stand at the sides where it can go on: left and right of a wall, a beam and a ridge, four ways round a floor and a roof, over a wall and a post (ui/arrows.gd). The cross toward one lights it and shows the next piece;
## the cross past the edge there lays it, and the next, for as long as he goes that way. From the second piece on the row keeps its line, and the next one's place is reckoned from the one at its end and from nothing else:
## it slips neither to a neighbour nor to another height. Time alone never lays: his look must first have gone so far toward the arrow since the press (MOVED), or a click held a little long would lay two.
## A fence goes on over the ground from its end toward where he looks, straight while he goes about straight on, and bends where he bends. What has no line of its own (a gable, a stair, a panel) goes on to the next place he looks at,
## once his look has moved.
## What has four ways (a floor, a footing, a slope of a roof) is laid as a field: the arrows stand round the last piece, and a look held clearly to another side turns the row there, on the same grid and at the same height, back and forth as one ploughs.
## What lies already is gone over and not laid twice.

const SHOWN := 0.16        ## the button held so long, and the arrows are there: none at a click
const MOVED := 0.05        ## his look has gone so far (radians) toward an arrow since the press before a second piece comes
const WALKED := 0.5        ## or he himself, in metres
const NEARLY := 0.55       ## so far (metres) before the edge the arrow lights already
const EVERY := 0.13        ## no sooner than this after the one before
const LEAD := 1.2          ## a fence goes on when he looks at the ground so far (metres) from its end,
const STRAIGHT := 0.35     ## and straight on until he looks so far aside (radians)
const ASIDE := 0.3         ## a field turns when he looks so far out over another of its sides (of a piece's length)
const TURN := 0.1          ## for so long (seconds): less is a slip
const LOW := 0.12          ## seen flatter than this (the sine), how far out he looks on a floor says nothing: then it goes by the angle, as a row does
const FAR := 15.0          ## a wall so far from him still stands in the way of his look
const DWELL := 0.35        ## so long at a place where none will stand, and he is told why

## One way the row can go on.
class Way:
	var end: Build.Piece               ## the piece it goes on from
	var i := 0                         ## which way: 1 or -1 along, 2 or -2 across or up a roof, 3 up
	var u := Vector3.ZERO              ## one metre of it
	var edge := Vector3.ZERO           ## the middle of the edge it goes out over
	var along := Vector3.ZERO          ## how that edge runs
	var at := Vector3.ZERO             ## where the next one lies,
	var a := 0.0                       ## and how it is turned
	var was := 0.0                     ## how far past the edge he looked at the press, in radians,
	var past := 0.0                    ## and now,
	var far := 0.0                     ## and in metres,
	var side := 0.0                    ## and of a field, how far farther than at the press: he may have laid the first from where he looked far out over it
	var seen := -1                     ## Build.version it was last weighed for
	var ghost: Snap.Ghost              ## the next one as it would stand,
	var free := false                  ## and whether it would
	var over: Build.Piece              ## the one that lies there already, of a field
	var lit := 0.0

static var first: Build.Piece
static var last: Build.Piece           ## the one the arrows stand round,
static var newest: Build.Piece         ## and the one laid last
static var ways: Array[Way] = []
static var line := 0                   ## which way the row lies, once it has two: 1, 2 or 3
static var now: Way                    ## the arrow he goes toward
static var ready := false              ## and he looks past the edge there: the next one is to be laid
static var time := 0.0
static var n := 0                      ## pieces laid
static var _from := Vector3.ZERO       ## where he stood, and looked, at the press
static var _look := Vector3.FORWARD
static var _k := ""                    ## what he has in hand,
static var _part := 0
static var _v := -1
static var _whole: Build.Kind          ## a field: the last piece as it is where nothing cuts it, for the grid,
static var _mid := Vector3.ZERO        ## and the middle of it,
static var _began := Vector3.INF       ## where on it he looked at the press,
static var _out := {}                  ## how far out over each side that was, in metres on the field [0] and by the angle [1],
static var _went := 0                  ## which way it goes now,
static var _toward := 0                ## and the other way he looks,
static var _held := 0.0                ## for how long
static var _stuck := 0.0               ## how long he has looked at a place where none will stand; under nought: he has been told

# ---------------------------------------------------------------- which ways there are

## Whether a kind lies in straight rows.
static func knows(k: String) -> bool:
	if not Build.KIND.has(k) or k in Shipyard.YARDS or Build.KIND[k].thing != "": return false
	return Build.KIND[k].fam in ["W", "E", "F", "f", "B", "I", "P", "R", "r"]

## Its ways, by its own axes.
static func _axes(K: Build.Kind) -> Dictionary:
	var s := K.s
	if K.corner: return {}
	match K.fam:
		"W": return {1: Vector3.RIGHT, 3: Vector3.UP}
		"B", "I", "E": return {1: Vector3.RIGHT}
		"P": return {3: Vector3.UP}
		"F", "f": return {1: Vector3.RIGHT, 2: Vector3.FORWARD}
		"R", "r": return {1: Vector3.RIGHT, 2: (s[2] - s[0]).normalized()}
	return {}

## Whether it goes on to four sides, and turns.
static func field() -> bool: return first != null and _axes(first.K0).has(2)

static func _way(end: Build.Piece, i: int, K: Build.Kind) -> Way:
	var j := absi(i)
	var axes := _axes(end.K0)
	if not axes.has(j) or not _axes(K).has(j): return null
	var w := Way.new()
	w.end = end
	w.i = i
	w.a = first.a
	if Snap._bent(K.k):
		w.edge = end.X * end.K0.s[1 if i > 0 else 0]
		w.u = (w.edge - end.at).normalized()
		return w
	var B := first.X.basis      # (a wall may have been turned round to show its better face: the ways are those of the row's first)
	w.u = B * (axes[j] as Vector3) * signf(i)
	# as far on as the one ends and the other begins; what is cut to its room ends sooner, but in a field, which keeps its grid
	var E := _whole if field() else end.K0
	var X := Transform3D(B, end.at) if field() else end.X
	var ends_ := -INF
	var begins := INF
	for q in E.s: ends_ = maxf(ends_, (X.basis * q).dot(w.u))
	for q in K.s: begins = minf(begins, (B * q).dot(w.u))
	w.at = end.at + w.u * (ends_ - begins)
	var m := 0
	for q in (E.s.slice(0, 4) if field() else E.s):      # (a footing has the corners of its foot after those of its top)
		if (X.basis * q).dot(w.u) < ends_ - 0.05: continue
		w.edge += X * q
		m += 1
	w.edge /= m
	w.along = B * (axes[2] if j == 1 and axes.has(2) else Vector3.UP if j == 1 else Vector3.RIGHT)
	return w

static func _add(end: Build.Piece, i: int, K: Build.Kind) -> Way:
	var w := _way(end, i, K)
	if w != null: ways.append(w)
	return w

# ---------------------------------------------------------------- begun, gone on, ended

## The first piece is laid and the button is down.
static func begin(p: Build.Piece, k: String, part: int, v: int, o: Vector3, d: Vector3, him: Vector3) -> void:
	stop()
	first = p
	last = p
	newest = p
	n = 1
	_k = k
	_part = part
	_v = v
	_from = him
	_look = d
	if not knows(p.k) or not knows(k): return
	_whole = Snap.of_size(k)
	_round(p)
	_began = _on_it(o, d) if field() else Vector3.INF
	for w in ways:
		_measure(w, o, d)
		_out[w.i] = [0.0, maxf(0.0, w.far)]
		_see(w, _began, o, d)
		w.was = w.past
		if _began.is_finite(): _out[w.i][0] = maxf(0.0, w.far)

## All the ways there are from it.
static func _round(p: Build.Piece) -> void:
	var K := Snap.of_size(_k)
	for j: int in _axes(K): for i: int in ([j] if j == 3 else [j, -j]): _add(p, i, K)
	_mid = Vector3.ZERO
	for q in _whole.s.slice(0, 4): _mid += q / 4.0
	_mid = p.at + first.X.basis * _mid

static func stop() -> void:
	first = null
	last = null
	newest = null
	_whole = null
	_out = {}
	_went = 0
	_toward = 0
	_held = 0.0
	_stuck = 0.0
	ways = []
	line = 0
	now = null
	ready = false
	time = 0.0
	n = 0

## One more of it is laid; the row goes on from there, and on its other side from where it began.
static func laid(p: Build.Piece) -> void:
	n += 1
	last = p
	newest = p
	if now == null: return
	var went := now
	if field():
		_go(went, p)
		return
	line = absi(went.i)
	ways = ways.filter(func(w: Way) -> bool: return w != went and absi(w.i) == line)
	var on := _add(p, went.i if not Snap._bent(p.k) else 1, Snap.of_size(_k))      # (a fence begins at the end it goes on from)
	if on != null: on.lit = went.lit
	now = null
	ready = false

## A field goes on from that one, laid now or before: the arrows stand round it.
static func _go(went: Way, p: Build.Piece) -> void:
	last = p
	_whole = Snap.of_size(_k)
	_went = went.i
	_toward = 0
	_held = 0.0
	ways = []
	_round(p)
	for w in ways: if w.i == went.i: w.lit = went.lit
	now = null
	ready = false

# ---------------------------------------------------------------- where he goes

## How far his look has gone out over the edge there, as he sees it: on this side or on that of the plane through his eye and the edge. (How far it is on the wall itself would be nothing to go by: along a long wall a hair's
## breadth of the mouse is ten metres.) Of the lines through the middle of that edge, the edge itself, upright, and level across the row, it is the one the row goes most squarely over as he sees it: so aside it is how far aside he
## looks that tells, and for a row straight away from him how high.
static func _measure(w: Way, o: Vector3, d: Vector3) -> void:
	var to := w.edge - o
	var far := to.length()
	if Snap._bent(_k):
		_bend(w)
		w.past = w.far / far
		return
	var N := Vector3.ZERO
	for l: Vector3 in ([to.cross(Vector3.UP)] if w.i == 3 else [w.along, Vector3.UP, w.u.cross(Vector3.UP)]):
		var M := l.cross(to).normalized()
		if absf(M.dot(w.u)) > absf(N.dot(w.u)): N = M
	var much := N.dot(w.u)
	w.past = asin(clampf(d.dot(N * signf(much)), -1.0, 1.0)) if absf(much) > 0.015 else -1.0
	w.far = w.past * far

## Where a fence goes on from that end: toward the ground he looks at.
static func _bend(w: Way) -> void:
	var s: Snap.Sight = Builder.sight
	var on := (w.edge - w.end.at).normalized()
	var v := Vector3(s.x - w.edge.x, 0.0, s.z - w.edge.z)
	var aside := on.signed_angle_to(v, Vector3.UP) if v.length() > 0.3 else 0.0
	w.far = v.length() - LEAD if absf(aside) < 1.7 else -LEAD - v.length()
	var by := 0.0 if absf(aside) < STRAIGHT or absf(aside) > 1.7 else roundf(aside / (PI / 12.0)) * PI / 12.0
	w.u = on.rotated(Vector3.UP, by)
	var at := w.edge + w.u
	var y := Build.bed_at(at.x, at.z)
	if absf(y - at.y) < 0.7: at.y = y
	if at.distance_squared_to(w.at) > 0.0001: w.seen = -1
	w.at = at
	w.a = atan2(-w.u.z, w.u.x)

## Where the next one lies, as he goes: null while he goes no way. ready: it is to be laid now.
static func aim(dt: float, k: String, part: int, v: int, o: Vector3, d: Vector3, him: Vector3) -> Snap.Ghost:
	time += dt
	ready = false
	now = null
	if first == null or ways.is_empty(): return null
	if k != _k or part != _part or v != _v: _other(k, part, v)
	if field(): return _field(dt, o, d, him)
	var most := 0.0
	var one := true      # no more than one is weighed in a frame
	for w in ways:
		if Build.of(w.end) == null: continue
		_measure(w, o, d)
		if w.seen != Build.version and one:
			one = false
			_weigh(w, him)
		if w.far < -NEARLY or d.dot((w.at - o).normalized()) < 0.3: continue
		var much := w.past if n > 1 else w.past - w.was
		if now == null or much > most:
			now = w
			most = much
	if now != null and now.seen != Build.version: _weigh(now, him)
	for w in ways: w.lit = move_toward(w.lit, 1.0 if w == now and w.free else 0.0, dt / 0.08)
	if now == null: return null
	ready = now.far > 0.0 and time > SHOWN and (n > 1 or now.past - now.was > MOVED or him.distance_to(_from) > WALKED) and _reached(now, him)
	if now.free or ready and n > 1 and not ends(now): return now.ghost
	ready = false
	return null

static func _reached(w: Way, him: Vector3) -> bool: return w.at.distance_to(him + Vector3.UP) < Snap.REACH + (5.0 if first.K.fam in ["R", "r", "I"] else 2.0)

## A field. The way it goes comes first, for as long as there is something to lay on it (at the beginning that is the way his look has gone since the press); then the other side he looks out over, and of two the one where none lies yet,
## so that no hole is left behind him; then on over what lies.
static func _field(dt: float, o: Vector3, d: Vector3, him: Vector3) -> Snap.Ghost:
	var on := _on_it(o, d)
	var one := true
	var goes: Way
	var most := 0.0
	for w in ways:
		if Build.of(w.end) == null: continue
		_see(w, on, o, d)
		if w.seen != Build.version and (one or w.far > -NEARLY):
			one = false
			_weigh(w, him)
		if _went != 0:
			if w.i == _went: goes = w
			continue
		var much := (on - _began).dot(w.u) if on.is_finite() and _began.is_finite() else w.past - w.was
		if much > most:
			goes = w
			most = much
	var to: Way
	if goes != null and goes.free and goes.far > 0.0: to = goes
	else:
		for w in ways:
			if w == goes or w.side < ASIDE * (w.at - w.end.at).length() or w.past < 0.01 or Build.of(w.end) == null: continue
			if goes != null and not w.free and goes.far > w.side: continue
			if to == null or w.free and not to.free or w.free == to.free and w.side > to.side: to = w
	if to != null and to != goes:
		if to.i != _toward: _held = 0.0
		_toward = to.i
		_held += dt
		ready = _held >= TURN
	else:
		_toward = 0
		_held = 0.0
		if to == null and goes != null and goes.far > 0.0: to = goes
		ready = to != null
	if _went == 0 and (time < SHOWN or to != null and to.past - to.was < MOVED and him.distance_to(_from) < WALKED): ready = false      # (a click held a little long)
	now = to if to != null else goes if goes != null and goes.far > -NEARLY else null
	for w in ways: w.lit = move_toward(w.lit, 1.0 if w == now and w.free else 0.0, dt / 0.08)
	if now == null or not _reached(now, him):
		now = null
		ready = false
		_stuck = 0.0
		return null
	if ready and now.over != null:
		_go(now, now.over)
		return null
	if now.free or now.over != null: _stuck = 0.0
	elif ready: _stuck += dt if _stuck >= 0.0 else 0.0
	ready = ready and now.free
	return now.ghost if now.over == null and (now.free or now == to) else null

## How far out over that edge he looks, on the field itself or by the angle.
static func _see(w: Way, on: Vector3, o: Vector3, d: Vector3) -> void:
	var flat := not on.is_finite()
	if flat: _measure(w, o, d)
	else:
		w.far = (on - w.edge).dot(w.u)
		w.past = (on - w.u * w.far - o).angle_to(d) * signf(w.far)
	w.side = w.far - (_out[w.i][int(flat)] if _out.has(w.i) else 0.0)

## Where he looks on the field, gone on as far as his look goes: no farther than what stands there before it. Too flat to say: nowhere (not finite).
static func _on_it(o: Vector3, d: Vector3) -> Vector3:
	var axes := _axes(first.K0)
	var N := first.X.basis * (axes[1] as Vector3).cross(axes[2]).normalized()
	var off := N.dot(_mid - o)
	var den := N.dot(d)
	if absf(off) < LOW * _mid.distance_to(o) or absf(den) < LOW / 2.0 or off / den < 0.0 or off / den > FAR + 5.0: return Vector3.INF
	var t := off / den
	var s: Snap.Sight = Builder.sight
	if s != null and s.air: s = Build.look(o, d, Main.it.hero.p, FAR)
	if s == null or s.air or s.p == null or s.t >= t: return o + d * t
	var at := o + d * s.t
	return at - N * N.dot(at - _mid)

## He has looked for a while at a place in the field where none will stand: he is to be told why, once. The field does not end by it: the wall at the end of a floor is no fault of his.
static func dwells() -> bool:
	if _stuck < DWELL: return false
	_stuck = -1.0
	return true

## Another of its sort has come to his hand by the wheel: the row goes on with that, if it has the same ways.
static func _other(k: String, part: int, v: int) -> void:
	_k = k
	_part = part
	_v = v
	var L := ways
	ways = []
	if not knows(k) or Build.KIND[k].fam != first.K.fam: return
	for w in L:
		var q := _add(w.end, w.i, Snap.of_size(k))
		if q == null: continue
		q.was = w.was
		q.lit = w.lit

## Whether there is room for one more there, and something that bears it.
static func _weigh(w: Way, him: Vector3) -> void:
	w.seen = Build.version
	w.over = Snap.there(Snap.of_size(_k), w.at, w.a, Build.near(w.at.x, w.at.z, 0.5)) if field() else null
	if w.over != null:
		w.ghost = null
		w.free = false
		return
	w.ghost = Snap.along(_k, w.at, w.a, him, first.loose)
	w.free = w.ghost.h > 0.0 and not w.ghost.taken and not ends(w)

## A wall does not go on out over the end of the floor, or of the wall, that the last one stands on.
static func ends(w: Way) -> bool:
	if first.loose or not first.K.fam in ["W", "E"] or absi(w.i) != 1: return false
	return _on_deck(w.end.at, w.end) and not _on_deck(w.at - w.u * 0.5, w.end) and w.at.y - Build.bed_at(w.at.x, w.at.z) > 0.12

static func _on_deck(at: Vector3, by: Build.Piece) -> bool:
	var z := first.X.basis.z
	for s: float in [0.0, 0.3, -0.3]: if absf(Build.deck(at.x + z.x * s, at.z + z.z * s, at.y + 0.1) - at.y) < 0.2: return true
	for q in Build.near(at.x, at.z, 2.4): if q != by and at.y - q.y > 0.3 and Build._by(q, at - Vector3(0, 0.12, 0), 0.14): return true
	return false

## Whether his look has moved since the press, for what has no ways of its own: so far to any side, or he himself.
static func moved(d: Vector3, him: Vector3) -> bool: return time > SHOWN and (n > 1 or d.angle_to(_look) > MOVED or him.distance_to(_from) > WALKED)

# ---------------------------------------------------------------- what is shown

## Whether the arrows are there: then no piece hangs where the row does not go.
static func shown() -> bool: return first != null and time > SHOWN and not ways.is_empty()

## The arrows: [where, which way, how far it is lit].
static func arrows() -> Array:
	var o := []
	if first == null or time < SHOWN: return o
	for w in ways: if w.free and Build.of(w.end) != null: o.append([w.edge + Vector3(0, 0.55 if first.K.fam == "E" else 0.0, 0), w.u, w.lit])
	return o
