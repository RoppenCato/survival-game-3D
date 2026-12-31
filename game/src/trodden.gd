class_name Trodden
## The ground round what he has built, as feet leave it: the grass short and thin along the walls, bare earth before the doors and at the foot of the stairs. By itself, gone when the house is gone, and never where he has painted himself.
## It lies in the same two pictures as all other ground (Land: paint for the colour, shade for how tall the grass is), laid over what was there; what is of ours is kept here, bit by bit, so that it can be taken up again. None of it is saved:
## it is reckoned out of what stands, a few walls each frame once nothing has been laid or taken for a moment.

const OUT := 0.85           ## how far from a wall it is trodden,
const TROD := 0.52          ## how much earth shows through there (under 0.4 it is still grass, paler),
const SHORT := 0.86         ## and how much of the grass is gone nearest the wall
const EARTH := 0.80         ## the middle of the bare earth before a door,
const SPOT := 1.25          ## and how wide it is
const BUDGET := 700         ## so many millionths of a second a frame

static var _seen := -1
static var _wait := 0.0
static var _due: Array[Build.Piece] = []
static var _want := {}      ## the land -> [its paint: {bit: how much earth}, its shade: {bit: how little grass}], as they are to be,
static var _next := {}      ## the same being reckoned
static var _ours := {}      ## and as they are now: {bit: [what was there, what we made of it]}

static func start() -> void:
	_seen = -1
	_due = []
	_want = {}
	_next = {}
	_ours = {}

## His own paint is about to be laid out anew (Land.paint_back): ours is taken up first, and laid again over that.
static func lift() -> void:
	for l: Land.Isle in _ours:
		var ours: Dictionary = _ours[l][0]
		for k: int in ours: if l.paint[k] == ours[k][1]: l.paint[k] = ours[k][0]
		if ours: l.due = true
		_ours[l][0] = {}
	_seen = -1

static func tick(dt: float) -> void:
	if _seen != Build.version:
		_seen = Build.version
		_wait = 0.3
		_due = []
		return
	if _wait < 0.0: return
	if _wait > 0.0:
		_wait -= dt
		if _wait > 0.0: return
		_wait = 0.0
		_next = {}
		_due = Build.parts.filter(func(p: Build.Piece) -> bool: return (p.K.fam == "W" or p.K.fam == "S") and p.slot < 0)
	var t := Time.get_ticks_usec()
	while _due:
		_round(_due.pop_back())
		if Time.get_ticks_usec() - t > BUDGET: return
	_want = _next
	_lay()
	_wait = -1.0

## All of it at once, for tests and pictures.
static func now() -> void:
	_seen = -1
	for i in 2000:
		tick(1.0)
		if _wait < 0.0 and _seen == Build.version: return

# ---------------------------------------------------------------- what is trodden

static func _round(p: Build.Piece) -> void:
	var l := Land.land_at(p.x, p.z)
	if l == null: return
	if not _next.has(l): _next[l] = [{}, {}]
	if p.K.fam == "S":
		var foot := _foot(p)
		if foot.y < 1e8 and _bare(foot, foot.y): _tread(l, 0, foot, foot, EARTH, 0.35, SPOT)
		return
	var g := Land.height(p.x, p.z)
	if p.y - g > 0.9 or p.y + p.K.s[2].y < g + 0.3: return      # it stands on another or on long legs, or is sunk in the ground
	var F := p.face()
	var a := F * p.K0.s[0]
	var b := F * p.K0.s[1]
	_tread(l, 0, a, b, TROD, 0.45, OUT + 0.25)
	_tread(l, 1, a, b, SHORT, 0.40, OUT)
	if p.k != "door": return
	for s: float in [-1.0, 1.0]:
		var at := F * Vector3(0, 0, s * 0.95)
		if _bare(at, p.y): _tread(l, 0, at, at, EARTH, 0.35, SPOT)

## Where one steps off a stair onto the ground, half a metre from it, though its lowest steps are sunk in it. y 1e9: it does not come down to it.
static func _foot(p: Build.Piece) -> Vector3:
	var low: Vector3 = p.K.s[0]
	var high: Vector3 = p.K.s[2]
	for i in 11:
		var q := high.lerp(low, i / 10.0)
		var at := p.X * Vector3(0, q.y, q.z)
		var g := Land.height(at.x, at.z)
		if at.y - g > (0.6 if i == 10 else 0.05): continue
		if i == 0: break
		at = p.X * Vector3(0, 0, q.z + signf(low.z - high.z) * 0.5)
		return Vector3(at.x, g, at.z)
	return Vector3(0, 1e9, 0)

## No floor of his lies there.
static func _bare(at: Vector3, y: float) -> bool: return Build.built(at.x, at.z, y + 0.3) < Land.height(at.x, at.z) + 0.12

## As much as `most` until `full` metres from the line between two places, less from there on and nothing `out` metres from it, a little ragged. what: 0 the paint, 1 the shade. Where two lie over each other the more of it.
static func _tread(l: Land.Isle, what: int, a: Vector3, b: Vector3, most: float, full: float, out: float) -> void:
	var into: Dictionary = _next[l][what]
	var bit := l.bit if what == 0 else 1.0 / l.res
	var w := l.pw if what == 0 else l.aw
	var h := l.ph if what == 0 else l.ah
	var x := Vector2(b.x - a.x, b.z - a.z)
	var long := x.length()
	if long > 0.0: x /= long
	for j in range(maxi(0, floori((minf(a.z, b.z) - out - l.z0) / bit)), mini(h, ceili((maxf(a.z, b.z) + out - l.z0) / bit))):
		for i in range(maxi(0, floori((minf(a.x, b.x) - out - l.x0) / bit)), mini(w, ceili((maxf(a.x, b.x) + out - l.x0) / bit))):
			var px := l.x0 + (i + 0.5) * bit
			var pz := l.z0 + (j + 0.5) * bit
			var q := Vector2(px - a.x, pz - a.z)
			var d := q.length() if long == 0.0 else Vector2(maxf(0.0, maxf(-q.dot(x), q.dot(x) - long)), q.cross(x)).length()
			d += Land._fn.get_noise_2d(px * 1.7, pz * 1.7) * 0.16
			if d >= out: continue
			var k := (j * w + i) * 4 + what
			var v := most * minf(1.0, (out - d) / (out - full))
			if v > into.get(k, 0.0): into[k] = v

# ---------------------------------------------------------------- laid over what was there

static func _lay() -> void:
	var lands := _ours.keys()
	for l in _want: if not l in lands: lands.append(l)
	for l: Land.Isle in lands:
		if not l in Land.isles: continue
		if not _ours.has(l): _ours[l] = [{}, {}]
		var want: Array = _want.get(l, [{}, {}])
		# the paint: never over his own, nor over gravel
		var ours: Dictionary = _ours[l][0]
		for k: int in ours.keys():
			if want[0].has(k) and not l.changed.has(k): continue
			if not l.changed.has(k) and l.paint[k] == ours[k][1]:
				l.paint[k] = ours[k][0]
				l.due = true
			ours.erase(k)
		for k: int in want[0]:
			if l.changed.has(k) or l.paint[k + 1] > 90: continue
			var was: int = ours[k][0] if ours.has(k) and l.paint[k] == ours[k][1] else l.paint[k]
			var v := maxi(was, roundi(want[0][k] * 255.0))
			ours[k] = [was, v]
			if l.paint[k] == v: continue
			l.paint[k] = v
			l.due = true
		# the grass: under a floor there is none already
		ours = _ours[l][1]
		var new := false
		for k: int in ours.keys():
			if want[1].has(k) and not l.bare.has(k): continue
			if not l.bare.has(k) and l.shade[k] == ours[k][1]:
				l.shade[k] = ours[k][0]
				new = true
			ours.erase(k)
		for k: int in want[1]:
			if l.bare.has(k): continue
			var was: int = ours[k][0] if ours.has(k) and l.shade[k] == ours[k][1] else l.shade[k]
			var v := maxi(was, roundi(want[1][k] * 255.0))
			ours[k] = [was, v]
			if l.shade[k] == v: continue
			l.shade[k] = v
			new = true
		if new: l.at.update(Image.create_from_data(l.aw, l.ah, false, Image.FORMAT_RGBA8, l.shade))

## Whether he has painted grass again where it would be trodden: a save must tell of it, though it is as it was before the house (Land.painted). Before it has been reckoned once, any bit may be such a one.
static func wants(l: Land.Isle, k: int) -> bool: return _want.is_empty() and not Build.parts.is_empty() or _want.has(l) and _want[l][0].has(k)

## How much of the grass is gone at a bit of the shade when nothing lies there any longer (Build._trim).
static func short(l: Land.Isle, k: int) -> int: return _ours[l][1][k][1] if _ours.has(l) and _ours[l][1].has(k) else l.shade_own[k]
