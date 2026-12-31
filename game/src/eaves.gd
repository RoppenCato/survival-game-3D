class_name Eaves
## Where a roof he builds ends it leans out by itself (Robin, 2026-12-30: "Its so easy to make a building into a square box. It would be nice if the roofs automatically helped lean out a bit and to give it more depth and volume"):
## past the gable by OUT, with wind-boards, the purlins' ends under them and a little rise toward the tip; past the wall by FOOT, bent outward, on a pole borne by the beams' ends. No piece of its own and free: it is part of the roof
## that is there, houses in old saves have it too, and it is anew whenever something beside it is laid or taken (refresh). What goes on (another roof, a wall that stands higher) gets none.
## A gable's strip is the outermost OUT of the same piece once more, cut by the card (cutBox), so that thatch and sod go on in their own pattern; the bending is the card's too (lean, shaders/cut.gdshaderinc).

const OUT := 0.50          ## how far past the gable,
const FOOT := 0.36         ## and past the eaves there were,
const LIFT := 0.12         ## and how much higher the tip is, at the top
const FAMS := ["R", "r", "H", "V", "I"]
enum {LEFT = 1, RIGHT = 2, LOW = 4, LOW2 = 8, ARM = 16, ARM_R = 32, ARM2 = 64, ARM2_R = 128, TOP = 256, LAST = 512, LAST2 = 1024}
const WALLED := 1 << 20     ## a wall or a gable stands at its top edge: its thatch ends in that, not in the room behind it
const FREE := 1 << 21      ## nothing at all is at its top edge: a board covers the end of its thatch (a lean-to that stands by itself showed a flat yellow cut)
const ROUND_L := 1 << 22   ## a short roof goes on round the corner of the house from its left end, or its right one, into another like it: a tower's skirt. The one whose right end it is draws what is between them, the lowest metre of a hip
const ROUND_R := 1 << 23
const OVER := 1 << 24       ## an inner corner: a ridge lies over its one upper edge, or over the other (OVER2), where another inner corner comes up from beyond it and this one was laid first
const OVER2 := 1 << 25
const HIP_L := 1 << 26      ## the ridge over it ends there, at its left end or its right, where the roof falls away to that side as well: its thatch goes on down round the hip
const HIP_R := 1 << 27
const GAP := 28            ## from this bit on: by how many centimetres its thatch goes on past its left end to close a joint in the row (7 bits), and past its right (fill)
const STEP := 42           ## and how many centimetres higher or lower it ends there, where the next piece lies a little higher or lower (6 bits, 32 for none), and at its right (rise)
const HAND := 0.5          ## a gap so wide between two pieces of a row is closed wherever it is,
const JOINT := 1.2         ## and one so wide where the roof goes on over it or under it; between two houses it stays open
const HID := 12            ## from this bit on: how much of its left end lies under a lower roof beside it, in steps of an eighth of a metre from the foot up (4 bits), and of its right
const PLAIN := 2048        ## the boards of its gable are plain ones
## LOW2: the foot of a piece's other slope (over the top, or round the corner); LAST: no roof goes on below, though it cannot bend out there

static func knows(k: Build.Kind) -> bool: return k.fam in FAMS

## Whether that one can matter to how this roof ends: it is asked for no farther than 1.9 m from its middle, from a metre under it to its top.
static func sees(p: Build.Piece, q: Build.Piece) -> bool:
	var r := 1.9 + q.K.r
	if (q.x - p.x) * (q.x - p.x) + (q.z - p.z) * (q.z - p.z) > r * r or q.y > p.y + 3.4: return false
	return q.y + (0.6 if q.K.fam in ["F", "f"] else 3.4) > p.y - 1.2

## How a piece that stands ends. While all round one place are asked after each other (Build._round, a save being read) each is worked out once: _known is empty when that begins and gone when it is over.
static var _known: Dictionary = {}
static var _keeps := false
static func ends_of(p: Build.Piece) -> int:
	if _keeps and _known.has(p): return _known[p]
	var e := ends(p, Build.near(p.x, p.z, 3.6))
	if _keeps: _known[p] = e
	return e

static func at_once(yes: bool) -> void:
	_keeps = yes
	_known.clear()
	_ridges.clear()

## How a piece ends, seen among those round it.
static func ends(p: Build.Piece, all: Array[Build.Piece]) -> int:
	if p.slot >= 0: return 0      # Arnor's house has its own
	var R: Array[Build.Piece] = []
	for q in all: if q != p and sees(p, q): R.append(q)
	var K := p.K
	var o := 0
	var x0 := K.ox - K.dx
	var x1 := K.ox + K.dx
	if K.fam == "I":
		for s: int in 2:
			var j := _ridge_joint(p, x1 if s else x0, 1.0 if s else -1.0, R)
			if j.x > 0.0: o |= _told(j, s)
			elif j.x == 0.0 and _ridge_ends(p, x1 if s else x0, 1.0 if s else -1.0, R): o |= RIGHT if s else LEFT
		return o | _on_hip(p, o, R)
	if K.corner == 1 or K.corner == 2:
		if K.corner == 2:
			for i in 2:
				var top := p.X * _foot_of(p, i) * Vector3(0, K.up, -1)
				if R.any(func(q: Build.Piece) -> bool: return q.K.corner == 2 and q.id > p.id and across(p.X.basis * _foot_of(p, i).basis.z, top, q)): o |= OVER2 if i else OVER
		for i in 2:
			var j := _joint(p, i, -1.0 if (i == 0) == (K.corner == 1) else 1.0, R)
			if j.x > 0.0: o |= _told(j, i)
		var both := true
		for i in 2: if not _low(p, _foot_of(p, i), -1.0, 1.0, 1.0, R): both = false
		if not both: return o
		o |= LOW | LOW2
		if K.corner == 1:
			var F := _foot_of(p, 0)
			if _borne(p.X * F, -1.0, 1.0, R): o |= ARM
			if not _goes_on(p, p.X * F * Vector3(-1.3, 0.05, 0.9), R): o |= LEFT
		return o
	var foot := K.s[0].z
	var top := K.s[2].z
	var low := K.cut == null or K.cut.z1 > 8.0
	var peak := p.X * Fit.crest(K).origin
	var S := R.filter(func(q: Build.Piece) -> bool: return not across(p.X.basis.z, peak, q, K.dx + 1.0) or q.K.corner != 0)      # without the other side of its own ridge, which need not end where this one does
	for s: int in 2:
		if K.askew and (K.cut.sides.x < 98.0 if s else K.cut.sides.z > -98.0): continue      # it goes on round the corner there
		var e := x1 if s else x0
		var w := 1.0 if s else -1.0
		if K.fam == "r" and K.corner == 0 and _round(p, p.X * Vector3(e, K.s[2].y, top), w, R):
			o |= ROUND_R if s else ROUND_L
			continue
		var j := _joint(p, 0, w, R)
		if j.x != 0.0:
			if j.x > 0.0: o |= _told(j, s)
			continue
		var free := true
		var on_ := 0      # another goes on from it only where it does so for more than a third of its height: the top of a lower house's roof against its gable is no more than a place where the two meet
		var hid := _hidden(p, e + w * 0.3, R)
		for i in 3:
			var z := lerpf(foot, top, 0.15 + 0.35 * i)
			var y := _high(K, z)
			var meets := _goes_on(p, p.X * Vector3(e + w * 0.3, y, z), S)
			on_ += int(meets and _goes_on(p, p.X * Vector3(e + w * 0.3, y, z), S, p.X.basis.x * w))
			meets = i < 2 and (meets or foot - z < hid * HIDE)
			if _full(p, p.X * Vector3(e + w * 0.3, y + 0.05, z), S, not meets) or _full(p, p.X * Vector3(e, y + 0.5, z), S, not meets): free = false
		if free and on_ < 2: o |= (RIGHT if s else LEFT) | hid << (HID + s * 4)
	for i in (2 if K.corner == 3 else 1):
		var F := Transform3D.IDENTITY if i == 0 else Fit.other_half(K)
		var on := low and (K.corner != 3 or K.rz > 0.7)
		if low and not _goes_on(p, p.X * F * Vector3(K.ox, -0.3, foot + 0.3), R): o |= LAST2 if i else LAST
		if on and _low(p, F, x0, x1, foot, R): o |= LOW2 if i else LOW
		if o & (LOW2 if i else LOW) and not K.askew:
			var l := x0
			var r := x1
			if _borne(p.X * F, l, foot, R) and not _bend(p, p.X * F, l, -1.0, R): o |= ARM2 if i else ARM
			if _borne(p.X * F, r, foot, R) and not _goes_on(p, p.X * F * Vector3(r + 0.3, 0.1, foot - 0.1), R): o |= ARM2_R if i else ARM_R
	if K.corner == 3 or _meets(p, R): o |= TOP
	elif K.fam == "R" and K.corner == 0 and (K.cut == null or K.cut.z0 < top):
		var W := R.filter(func(q: Build.Piece) -> bool: return q.K.fam == "W" or q.K.fam == "G")
		var by := 0
		for i in 3: by += int(_full(p, p.X * Vector3(lerpf(x0, x1, 0.15 + 0.35 * i), K.s[2].y + 0.2, top), W))
		if by > 1: o |= WALLED
	if o & TOP: o |= _on_hip(p, o, R)
	if o & (TOP | WALLED) == 0 and K.corner == 0 and (K.cut == null or K.cut.z0 < top) and _bare(p, x0, x1, top, R): o |= FREE
	if o & (LEFT | RIGHT) and not carved(p, o): o |= PLAIN
	return o

## Whether another short roof begins where this one's upper corner is, along the wall that goes off there.
static func _round(p: Build.Piece, at: Vector3, w: float, R: Array[Build.Piece]) -> bool:
	for q in R:
		if q.K.fam != "r" or q.K.corner or absf(q.y - p.y) > 0.06 or q.X.basis.z.dot(p.X.basis.x * w) < 0.98: continue
		if (q.X * Vector3(q.K.ox - w * q.K.dx, q.K.s[2].y, q.K.s[2].z)).distance_to(at) < 0.1: return true
	return false

static func _bare(p: Build.Piece, x0: float, x1: float, top: float, R: Array[Build.Piece]) -> bool:
	for i in 3:
		var x := lerpf(x0, x1, 0.15 + 0.35 * i)
		if _goes_on(p, p.X * Vector3(x, p.K.s[2].y + 0.1, top - 0.25), R) or _full(p, p.X * Vector3(x, p.K.s[2].y + 0.2, top), R): return false
	return true

# ---------------------------------------------------------------- which gables have the carved boards and the horns

const SEEKS := 9           ## a ridge is followed so many metres in from its gable
const RISES := 0.9         ## and what goes so much higher there is the house, and this one only something at it (a raised roof over the smoke is no more than 0.8)

## Only a house's great gable is carved (three judges of whole houses, 2026-12-31: on every gable, gate and lean-to "They stop meaning anything"; how it is told, mine): a slope that goes up to a ridge, under which there are walls, and which does
## not run into something higher. So a lean-to, a gate on posts, a porch and a wing have plain boards. Shift and the wheel on it changes that (Builder), and what he has chosen stays (Piece.boards).
static func carved(p: Build.Piece, e: int) -> bool:
	if p.boards: return p.boards > 0
	var top: Variant = _peak(p, e)
	if top == null: return false
	var s := 1.0 if e & LEFT and not e & RIGHT else -1.0      # in from its free end
	var w := p.X.basis.x * s
	var at: Vector3 = top + p.X.basis.x * (p.K.ox - s * p.K.dx)
	var key := (at * 8.0 + w).round()
	if not _ridges.has(key): _ridges[key] = _great(p, at, w)
	var yes: bool = _ridges[key]
	if not _keeps: _ridges.clear()
	return yes

static var _ridges := {}      ## the same of a whole gable, while many are asked at once
static func _great(p: Build.Piece, at: Vector3, w: Vector3) -> bool:
	var walls := false
	var d := Vector3(-w.z, 0, w.x) * 1.7      # and a roof no wider than a smoke hole's is a small one
	var by := at + w * 0.45
	if not Build.near(by.x, by.z, 3.0).any(func(q: Build.Piece) -> bool: return q.K.fam in ["R", "r"] and maxf(Build._top(q, by + d, 0.05, 0.0), Build._top(q, by - d, 0.05, 0.0)) > at.y - 2.1): return false
	for i in SEEKS:
		var u := at + w * (0.45 + i)
		var on := false
		for q in Build.near(u.x, u.z, 3.4):
			if q == p:
				on = on or i < 2
				continue
			if q.K.fam in ["R", "r", "H", "V"]:
				var h := Build._top(q, u, 0.05, 0.0)
				if h > u.y + RISES: return false
				if h > u.y - 0.5: on = true
			elif q.K.fam in ["W", "G"] and q.y < u.y:
				if q.y + q.K.s[2].y > u.y + RISES and Build._by(q, u + Vector3.UP * RISES, 0.5): return false
				if q.y > u.y - 6.0 and Vector2(q.x - u.x, q.z - u.z).length() < 3.4: walls = true
		if not on: break
	return walls

## Whether its boards are to be others than they are, since something went up or was taken farther in.
static func turns(p: Build.Piece) -> bool: return p.K.fam in ["R", "r"] and p.eaves & (LEFT | RIGHT) != 0 and carved(p, p.eaves) == (p.eaves & PLAIN != 0)

## Where the slope it is of meets its other side at the top, over its own middle; null where it ends against a wall or in the air.
static func _peak(p: Build.Piece, e: int) -> Variant:
	if e & TOP: return p.X * (Fit.crest(p.K).origin * Vector3(0, 1, 1))
	var q := p
	for i in 6:
		var at := q.X * Vector3(0, q.K.s[2].y, q.K.s[2].z)
		var R := Build.near(at.x, at.z, 3.0)
		if q != p and (q.K.corner == 3 or _meets(q, R)): return p.X * Vector3(0, (p.inv * at).y, (p.inv * at).z)
		var up: Build.Piece = null
		for r in R:
			if r == q or not r.K.fam in ["R", "r"] or absf(r.y + r.K.s[0].y - at.y) > 0.12: continue
			for way in (2 if r.K.corner == 3 else 1):      # (one that goes over the top has a foot on either side)
				var F := r.X if way == 0 else r.X * Fit.other_half(r.K)
				var f := F * Vector3(0, r.K.s[0].y, r.K.s[0].z)
				if F.basis.z.dot(q.X.basis.z) > 0.95 and absf((f - at).dot(q.X.basis.z)) < 0.12 and absf((f - at).dot(q.X.basis.x)) < 1.2: up = r
		if up == null: return null
		q = up
	return null

## A gable's own: all the pieces whose ends stand in the one plane, one over the other and on both sides of its ridge.
static func gable_of(p: Build.Piece) -> Array[Build.Piece]:
	var o: Array[Build.Piece] = [p]
	var i := 0
	while i < o.size():
		var q := o[i]
		i += 1
		for r in Build.near(q.x, q.z, 3.6):
			if r in o or not r.eaves & (LEFT | RIGHT) or not r.K.fam in ["R", "r"] or absf(sin(r.a - q.a)) > 0.05: continue
			for a: Vector2 in [Vector2(q.K.ox - q.K.dx, LEFT), Vector2(q.K.ox + q.K.dx, RIGHT)]: for b: Vector2 in [Vector2(r.K.ox - r.K.dx, LEFT), Vector2(r.K.ox + r.K.dx, RIGHT)]:
				if not q.eaves & int(a.y) or not r.eaves & int(b.y) or r in o: continue
				if absf((r.X * Vector3(b.x, 0, 0) - q.X * Vector3(a.x, 0, 0)).dot(q.X.basis.x)) < 0.05: o.append(r)
	return o

## The frame in which a corner's foot lies toward +z: 0 its own, 1 the one round the corner.
static func _foot_of(_p: Build.Piece, i: int) -> Transform3D: return Transform3D.IDENTITY if i == 0 else Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3.ZERO)

## One slope of a roof piece in its own measure: [its foot's middle, its top's middle, how far it goes to either side of that]. i: 1 the other one, over the top or round the corner.
static func _slope(K: Build.Kind, i: int) -> Array:
	if K.corner == 1 or K.corner == 2: return [Vector3(1, 0, 0), Vector3(-1, K.up, 0), 1.0] if i else [Vector3(0, 0, 1), Vector3(0, K.up, -1), 1.0]
	var f := K.s[4 if i else 0]
	return [Vector3(K.ox, f.y, f.z), Vector3(K.ox, K.s[2].y, K.s[2].z), K.dx]

## Another piece of the same row goes on from that end of a slope. A roof ends where the roof does, not where one piece does (Angus, GD, 2026-12-31, of three short roofs of Robin's with a metre between them, each with boards of its own down the middle of the thatch):
## laid freely they lie a hand's breadth or two apart or over each other, one is broader than the next, one a little higher. Gives [so far, so much higher at its end]. So far is -1: one lies against it, or over its end and past it; more than nought: so far its own thatch goes on to close the joint, half of it, or
## all where a corner is on the other side, which cannot; 0: there is none. i: which slope of a corner; w: 1 its right end, as that slope sees it, -1 its left.
static func _joint(p: Build.Piece, i: int, w: float, R: Array[Build.Piece]) -> Vector2:
	var bent: bool = p.K.corner == 1 or p.K.corner == 2
	var F := _foot_of(p, i) if bent else Transform3D.IDENTITY
	var inv := F.affine_inverse() * p.inv
	var own := _slope(p.K, 0)      # in the measure of F both slopes of a corner are as its first
	var foot: Vector3 = own[0]
	var top: Vector3 = own[1]
	var edge: float = foot.x + w * float(own[2])
	var pitch := Fit._pitch(p.K.k)
	var met: Array[float] = [1e9, 1e9, 1e9]
	var by: Build.Piece = null
	var up := 0.0
	for q in R:
		if q == p or not q.K.fam in ["R", "r", "H", "V"] or q.K.askew or absf(Fit._pitch(q.K.k) - pitch) > 0.01: continue
		var turned: bool = q.K.corner == 1 or q.K.corner == 2
		for n in (2 if q.K.corner else 1):
			var S := _slope(q.K, n)
			var a: Vector3 = inv * (q.X * (S[0] as Vector3))
			var b: Vector3 = inv * (q.X * (S[1] as Vector3))
			if absf(a.x - b.x) > 0.1 or b.z > a.z - 0.1 or absf(a.y + (a.z - foot.z) * pitch - foot.y) > 0.3: continue      # it falls another way, or in another sheet
			if turned:      # it has a whole end on one side only
				var e: Vector3 = inv * (q.X * (Vector3(1, 0, 1) if q.K.corner == 2 else Vector3(1, 0, -1) if n else Vector3(-1, 0, 1)))
				if (e.x - a.x) * w > 0.0: continue
			var past: float = (a.x - edge) * w + float(S[2])
			if past < -0.02 or past < 0.02 and q.id < p.id: continue
			var gap := maxf(0.0, past - 2.0 * float(S[2]))
			if gap > JOINT: continue
			for k in 3:
				var z := lerpf(foot.z, top.z, 0.15 + 0.35 * k)
				if z < b.z - 0.05 or z > a.z + 0.05 or gap >= met[k]: continue
				met[k] = gap
				by = q
				up = a.y + (a.z - foot.z) * pitch - foot.y
	var wide := 0.0
	var on := 0
	for g in met: if g <= JOINT:
		on += 1
		wide = maxf(wide, g)
	if on < 2: return Vector2.ZERO      # it meets no more than a corner of it
	if wide < 0.015: return Vector2(-1, 0)
	var at := func(z: float, up: float) -> Vector3: return p.X * F * Vector3(edge + w * wide / 2.0, foot.y + (foot.z - z) * pitch + up, z)
	if wide > HAND and not _goes_on(p, at.call(top.z - 0.3, 0.2 - 0.3 * pitch), R) and not _goes_on(p, at.call(top.z - 0.3, 0.2), R) and not _goes_on(p, at.call(foot.z + 0.3, 0.2), R): return Vector2.ZERO      # over it, on the other side of the top, under it
	for k in 3: if _full(p, at.call(lerpf(foot.z, top.z, 0.15 + 0.35 * k), 0.5), R, false): return Vector2.ZERO      # a wall goes up between them
	var corner: bool = by.K.corner == 1 or by.K.corner == 2
	if bent and (not corner or p.id > by.id): return Vector2(-1, 0)
	return Vector2(wide + 0.01, up) if corner else Vector2(maxf(wide / 2.0, wide - OUT) + 0.01, up / 2.0)      # (past half of it where the other sees nobody on this side and leans out)

## The same of a ridge he has laid: another in line with it, or the peak of a hip.
static func _ridge_joint(p: Build.Piece, edge: float, w: float, R: Array[Build.Piece]) -> Vector2:
	var wide := 1e9
	var up := 0.0
	var peak := false
	for q in R:
		if q == p or q.K.fam != "I" and q.K.corner != 1: continue
		var l := p.inv * (q.X * (Vector3(q.K.ox, 0, 0) if q.K.fam == "I" else Vector3(-1, q.K.up, -1)))
		if absf(l.y) > 0.2 or absf(l.z) > 0.3 or q.K.fam == "I" and absf(q.X.basis.x.dot(p.X.basis.x)) < 0.996: continue
		var past := (l.x - edge) * w + (q.K.dx if q.K.fam == "I" else 0.0)
		if past < -0.02 or q.K.fam == "I" and past < 0.02 and q.id < p.id: continue
		var gap := maxf(0.0, past - (2.0 * q.K.dx if q.K.fam == "I" else 0.0))
		if gap >= wide: continue
		wide = gap
		up = l.y
		peak = q.K.fam != "I"
	if wide > JOINT: return Vector2.ZERO
	if wide < 0.015: return Vector2.ZERO if peak else Vector2(-1, 0)
	if wide > HAND and not _roof_at(p, edge + w * wide / 2.0, R): return Vector2.ZERO
	return Vector2(wide + 0.01, up) if peak else Vector2(maxf(wide / 2.0, wide - OUT) + 0.01, up / 2.0)

static func _roof_at(p: Build.Piece, x: float, R: Array[Build.Piece]) -> bool: return _goes_on(p, p.X * Vector3(x, -0.2, 0.2), R) or _goes_on(p, p.X * Vector3(x, -0.2, -0.2), R)

static func _told(j: Vector2, s: int) -> int: return clampi(roundi(j.x * 100.0), 1, 127) << (GAP + s * 7) | clampi(roundi(j.y * 100.0) + 32, 1, 63) << (STEP + s * 6)

## How far its thatch goes on past an end to close a joint. s: 0 its left end, 1 its right; of a corner its first slope's whole end, and its other's.
static func fill(e: int, s: int) -> float: return 0.0 if e <= 0 else ((e >> (GAP + s * 7)) & 127) / 100.0

## And how much higher it ends there than it begins.
static func rise(e: int, s: int) -> float: return 0.0 if fill(e, s) == 0.0 else (((e >> (STEP + s * 6)) & 63) - 32) / 100.0

static func _high(K: Build.Kind, z: float) -> float:
	return K.roof_at(K.ox, z) if K.corner == 3 else (K.s[0].z - z) * Fit._pitch(K.k)

## Another roof goes on there in the same sheet. out: away from this one's end; what falls away that way is a lean-to against the gable, however near it lies to a low roof.
static func _goes_on(p: Build.Piece, w: Vector3, R: Array[Build.Piece], out := Vector3.ZERO) -> bool:
	for q in R:
		if q == p or not q.K.fam in ["R", "r", "H", "V"] or q.K.corner == 0 and q.X.basis.z.dot(out) > 0.9: continue
		var h := Build._top(q, w, 0.02, 0.0)
		if h > -1e8 and absf(h - w.y) < 0.55: return true
	return false

const HIDE := 0.125
## How many steps up from its foot the end of a slope lies under a lower roof that comes up against it: what would lean out there would hang in the loft of the lower house.
static func _hidden(p: Build.Piece, x: float, R: Array[Build.Piece]) -> int:
	var foot := p.K.s[0].z
	for i in 15:
		var z := foot - i * HIDE
		if z < p.K.s[2].z: return i
		var w := p.X * Vector3(x, _high(p.K, z), z)
		if not R.any(func(q: Build.Piece) -> bool: return q.K.fam in ["R", "r", "H", "V"] and Build._top(q, w, 0.02, 0.0) > w.y + 0.02): return i
	return 15

const WHOLE := Vector4(99, 0, 99, 0)      ## cutTop: nothing is cut
const THICK := 3           ## so many steps farther up its underside still lies under the lower roof

## Where its ends meet another roof lower or higher than this: [left, right, left from, right from], none where neither is so.
## left, right: it comes down on a lower one, and that one's own surface (his feet's; the thatch lies a hand's breadth over it) is y = x + y*x + z*z in this piece's measure, w between where along its slope that holds (_along). What lies under it is not drawn, and nothing else is missing:
## sod is half a metre thick, and cut off straight at the last hidden step it left a dark hole over the lean-to (Neil's cottage, 2026-12-31).
## left from, right from: it is the lower one, its top against the other's end: the corner of the higher roof goes over it, and what leans out here begins where that ends (x, along its own slope).
## And last, how its top goes down under the roof that goes on above it (_below).
static func unders(p: Build.Piece, e: int, all: Array[Build.Piece]) -> Array[Vector4]:
	var o: Array[Vector4] = [WHOLE, WHOLE, FROM_TOP, FROM_TOP, _below(p, all)]
	var none: Array[Vector4] = []
	var any := o[4] != Vector4.ZERO
	if p.K.corner != 0 and p.K.corner != 3 or p.K.fam == "I" or not e & (LEFT | RIGHT): return o if any else none
	for s: int in 2:
		if not e & (RIGHT if s else LEFT): continue
		var w := 1.0 if s else -1.0
		var edge := p.K.ox + p.K.dx * w
		if (e >> (HID + s * 4)) & 15:
			o[s] = _over(p, e, edge + w * 0.3, (e >> (HID + s * 4)) & 15, all)
			any = any or o[s] != WHOLE
		if p.K.corner == 0 and _corner_over(p, edge, w, all):
			o[2 + s] = Vector4(p.K.s[2].z + OUT, 0, 0, 0)
			any = true
	return o if any else none

const FROM_TOP := Vector4(-99, 0, 0, 0)

## How much lower the thatch lies that another roof covers, by what lies over it and what it is itself: straw (s), sod (t), the low straw (l). [so much, whole as far down as this from the foot of the one above, none left from here on]. Measured on the shapes, every one over every other (eaves_test, "covered").
## Each shape's own top ends in a straight cut, and stood up to 4 cm out of the straw that lies over it, sod up to 14, a low roof 21: flat patches in another shade, straight along the upper edge, that looked as if their texture were missing (Angus, GD, 2026-12-31).
## Sod over sod, and low straw under steep, only as far as they are seen to: just below the steep one's rods the two grow into each other. (All of it down, 24 cm, the low roof had a step, and at the gable its wind-board stood up free: Earl, on every veranda.) Its underside, and so the room within, stays as it is.
const LAID := {"ss": Vector3(0.065, 0.10, 0.42), "st": Vector3(0.11, 0.50, 0.95), "ts": Vector3(0.06, 0.40, 0.62), "tt": Vector3(0.075, 0.18, 0.44),
	"sl": Vector3(0.12, 0.34, 1.0), "tl": Vector3(0.14, 0.42, 1.0), "ls": Vector3(0.11, 0.04, 0.42), "lt": Vector3(0.18, 0.02, 0.46), "ll": Vector3(0.065, 0.10, 0.42)}
const DEEPEST := 0.25

static func _straw(p: Build.Piece) -> String: return "t" if p.k.begins_with("roofT") or Looks.turf(p.k, p.v) else "l" if Fit._pitch(p.K.k) < 0.8 else "s"

## How far the top of a roof goes down under the one above it: [how much, from its top whole so far down its slope, none left there]; nought where nothing lies over it.
static func _below(p: Build.Piece, all: Array[Build.Piece]) -> Vector4:
	if not p.K.fam in ["R", "r", "H", "V"] or p.K.corner == 3: return Vector4.ZERO
	var o := Vector4.ZERO
	var own := _slope(p.K, 0)
	var foot: Vector3 = own[0]
	var top: Vector3 = own[1]
	var pitch := Fit._pitch(p.K.k)
	for i in (1 if p.K.corner == 0 else 2):
		var inv := (_foot_of(p, i).affine_inverse() if i else Transform3D.IDENTITY) * p.inv
		for q in all:
			if q == p or not q.K.fam in ["R", "r", "H", "V"]: continue
			for n in (2 if q.K.corner else 1):
				var S := _slope(q.K, n)
				var a: Vector3 = inv * (q.X * (S[0] as Vector3))
				var b: Vector3 = inv * (q.X * (S[1] as Vector3))
				if absf(a.x - b.x) > 0.1 or b.z > a.z - 0.1: continue      # it falls another way
				var past := a.z - top.z                     # so far down this one's slope its foot is,
				var up := a.y - (top.y - past * pitch)      # and so much higher than this one there
				if past < -0.45 or past > 1.2 or up < -0.12 or up > 0.3 or b.z > top.z - 0.4: continue      # (nor is one beside it, laid a little higher, over it)
				if p.K.corner == 1:      # it comes to a point at the top, at its whole end
					if absf(a.x + (1.0 if i == 0 else -1.0)) > float(S[2]) + 0.3: continue
				elif absf(a.x - foot.x) > float(S[2]) + float(own[2]) - 0.15: continue
				var l: Vector3 = LAID[_straw(q) + _straw(p)]
				if absf(past) > 0.03 or up < -0.02: l = Vector3(maxf(l.x + 0.03, 0.11), maxf(l.y, 0.56), maxf(l.z, 1.0))      # laid freely the courses do not fall in step: all that is covered goes down
				var much := clampf(l.x - up, 0.0, DEEPEST)
				if much > o.x + 0.001 or much > o.x - 0.001 and past + l.y > o.y: o = Vector4(much, maxf(0.0, past + l.y), past + l.z, 0.0)
	return o

## The same in one number for the card (lean.z, below nought), as cut.gdshaderinc and homes_bake.gd take it apart: whole centimetres, and two steps of two. The shape itself may be drawn out (round corners) or cut off at the top.
static func _told_below(K: Build.Kind, u: Vector4) -> float:
	if u.x < 0.005: return 0.0
	var F := Fit.stretch(K)
	var made: float = Build.KIND[K.k].s[2].z if K.corner == 0 else -1.0      # where the top of its shape is
	var top: float = K.s[2].z if K.corner == 0 else -1.0
	var a := ((top + u.y) - F.origin.z) / F.basis.z.z - made
	var b := ((top + u.z) - F.origin.z) / F.basis.z.z - made
	return -(roundf(u.x * 100.0) * 10000.0 + clampf(roundf(a * 50.0), 0.0, 98.0) * 100.0 + clampf(roundf(b * 50.0), clampf(roundf(a * 50.0), 0.0, 98.0) + 1.0, 99.0))

static func _over(p: Build.Piece, e: int, x: float, hid: int, all: Array[Build.Piece]) -> Vector4:
	var foot := p.K.s[0].z
	var l := Vector3(x, 0, foot)
	var on: Build.Piece = null
	var high := -1e8
	for q in all:
		if q == p or not q.K.fam in ["R", "r", "H", "V"]: continue
		var h := Build._top(q, p.X * l, 0.02, 0.0)
		if h > high:
			high = h
			on = q
	if on == null: return WHOLE
	var a := _sheet(on, p.X * l) - p.y
	var b := (_sheet(on, p.X * (l + Vector3(0.1, 0, 0))) - p.y - a) / 0.1
	var c := (_sheet(on, p.X * (l + Vector3(0, 0, 0.1))) - p.y - a) / 0.1
	# the lower roof ends with this one's wall: what leans out past that is this one's corner, whole
	var ends_ := e & LOW != 0 and not all.any(func(q: Build.Piece) -> bool: return q != p and q.K.fam in ["R", "r", "H", "V"] and Build._top(q, p.X * Vector3(x, 0, foot + 0.2), 0.0, 0.0) > p.y - 0.6)
	return Vector4(a - b * l.x - c * l.z, b, c, _along(foot - (hid + THICK) * HIDE, foot + 0.02 if ends_ else 3.8))

## Two places along a slope in one number, as cut.gdshaderinc takes it apart: the second in steps of an eighth.
static func _along(from: float, to: float) -> float: return clampf(from, -3.9, 3.9) + 8.0 * clampi(roundi((to + 4.0) * 8.0), 0, 63) - 4096.0

## The corner where another roof leans out both past its gable and past its wall lies over the upper end of what leans out here.
static func _corner_over(p: Build.Piece, edge: float, w: float, all: Array[Build.Piece]) -> bool:
	var at := p.X * Vector3(edge + w * 0.25, p.K.s[2].y, p.K.s[2].z + 0.25)
	for q in all:
		if q == p or not q.K.fam in ["R", "r"] or q.K.corner != 0 or absf(cos(q.a - p.a)) > 0.1 or absf(q.y - at.y) > 0.5: continue
		var l := q.inv * at
		var side := l.x - q.K.ox
		if l.z - q.K.s[0].z < 0.05 or l.z - q.K.s[0].z > 0.45 or absf(side) < q.K.dx + 0.05 or absf(side) > q.K.dx + 0.45: continue
		var its := ends_of(q)
		if its & LOW and its & (RIGHT if side > 0.0 else LEFT): return true
	return false

## How high a roof's surface is there, going on past its own edges.
static func _sheet(q: Build.Piece, at: Vector3) -> float:
	var l := q.inv * at
	return q.y + (0.05 + q.K.roof_at(l.x, l.z) if q.K.corner else q.K.dy0 + (q.K.dy1 - q.K.dy0) * (l.z - q.K.dz0) / (q.K.dz1 - q.K.dz0))

## The same surface in the measure of a shape that stands so in the piece.
static func _in(u: Vector4, T: Transform3D) -> Vector4:
	if u == WHOLE: return u
	var n := Vector3(u.y, 0, u.z)
	return Vector4(u.x + n.dot(T.origin) - T.origin.y, n.dot(T.basis.x), n.dot(T.basis.z), u.w)

## Something stands there. roofs: a roof is something, too.
static func _full(p: Build.Piece, w: Vector3, R: Array[Build.Piece], roofs := true) -> bool:
	for q in R:
		if not roofs and q.K.fam in ["R", "r", "H", "V"]: continue
		if q == p or not q.K.fam in ["W", "G", "F", "f", "S", "H", "V", "R", "r"]: continue
		if q.K.corner and Build._top(q, w, 0.0, 0.0) < w.y: continue
		if q.K.cut != null and q.K.fam in ["W", "G"]:      # it was cut to go under a slope: over that is nothing of it
			var l := q.inv * w
			if l.y > q.K.cut.high(l.x) + (0.05 if q.out == 0 else -0.12): continue      # one pushed out stands under what leans out there
		if Build._by(q, w, 0.06): return true
	return false

## Its eaves can go out: no roof goes on below, nothing stands before them nor goes up from there.
static func _low(p: Build.Piece, F: Transform3D, x0: float, x1: float, foot: float, R: Array[Build.Piece]) -> bool:
	for i in 3:
		var x := lerpf(x0, x1, 0.15 + 0.35 * i)
		if p.K.corner == 2: x = 0.95      # an inner corner has but a point of it
		if _goes_on(p, p.X * F * Vector3(x, -0.3, foot + 0.3), R) or _full(p, p.X * F * Vector3(x, -0.22, foot + 0.45), R) or _full(p, p.X * F * Vector3(x, 0.55, foot), R): return false
	return true

## A wall stands under its foot there, high enough to bear a beam's end.
static func _borne(X: Transform3D, x: float, foot: float, R: Array[Build.Piece]) -> bool:
	for q in R: if q.K.fam == "W" and q.out == 0 and Build._by(q, X * Vector3(x * 0.96, -0.55, foot), 0.12) and Build._by(q, X * Vector3(x * 0.96, -1.1, foot), 0.12): return true
	return false

## An inner corner is beside it: there the eaves of both sides cross, and no beam comes out.
static func _bend(p: Build.Piece, X: Transform3D, x: float, w: float, R: Array[Build.Piece]) -> bool:
	for q in R: if q != p and q.K.corner == 2 and q.at.distance_squared_to(X * Vector3(x + w, 0, 0)) < 0.1: return true
	return false

static func _meets(p: Build.Piece, R: Array[Build.Piece]) -> bool:
	var top := p.X * Fit.crest(p.K).origin
	for q in R:
		if q == p or absf(q.y - p.y) > 0.4 and q.K.fam != "I": continue
		if q.K.fam == "I" and absf(q.y - top.y) < 0.6 and Vector2(q.x - top.x, q.z - top.z).length() < 0.6: return true
		if across(p.X.basis.z, top, q, p.K.dx): return true
	return false

const APART := 0.32     ## no farther from each other two slopes that meet at the top: so much the thatch over it covers

## Whether the thatch over the top of a slope is this one's to bear: of two that meet always the same side, so that a row of them has one ridge, however the pieces of the two sides lie to each other.
static func closes(p: Build.Piece, top: Vector3, R: Array[Build.Piece]) -> bool:
	var second := _second(p)
	return R.any(func(q: Build.Piece) -> bool: return q != p and (q.K.corner == 2 or not second) and across(p.X.basis.z, top, q, p.K.dx))

## Whether he has laid a ridge over all of its top: one, or several in a row.
static func ridged(p: Build.Piece, top: Vector3, R: Array[Build.Piece]) -> bool:
	var L: Array[Vector2] = []
	for q in R:
		if q.K.fam != "I" or absf(q.y - top.y) > 0.6 or absf(q.X.basis.x.dot(p.X.basis.x)) < 0.98: continue
		var d := q.X * Vector3(q.K.ox, 0, 0) - top
		if absf(d.dot(p.X.basis.z)) < 0.6: L.append(Vector2(d.dot(p.X.basis.x) - q.K.dx, d.dot(p.X.basis.x) + q.K.dx))
	L.sort()
	var to := -p.K.dx
	for q in L: if q.x < to + 0.3: to = maxf(to, q.y)
	return to > p.K.dx - 0.3

## A slope comes up from the other side to the same top, the middle of a slope's upper edge that falls away along z: a straight one, or an inner corner, where a house goes round (Neil, 2026-12-31: the ridge "stops a metre short on either side").
## Laid freely the two sides need not begin at the same place, nor meet to a hair. half: how far this one's top goes to either side.
static func across(z: Vector3, top: Vector3, q: Build.Piece, half := 1.0) -> bool:
	if q.K.corner == 0:
		if not q.K.fam in ["R", "r"] or z.dot(q.X.basis.z) > -0.98: return false
		var d := q.X * Fit.crest(q.K).origin - top
		return absf(d.y) < APART and absf(d.dot(q.X.basis.z)) < APART and absf(d.dot(q.X.basis.x)) < half + q.K.dx - 0.3
	if q.K.corner != 2: return false
	var l := q.inv * top
	if absf(l.y - q.K.up) > 0.14: return false
	return z.dot(q.X.basis.z) < -0.98 and absf(l.z + 1.0) < 0.14 and absf(l.x) < 1.0 or z.dot(q.X.basis.x) < -0.98 and absf(l.x + 1.0) < 0.14 and absf(l.z) < 1.0

## A ridge goes round the corner of the house over the peak of this outer corner: an inner one stands on the other side of it, and a slope between them.
static func under_ridge(p: Build.Piece) -> bool:
	var at := p.X * Vector3(-1, p.K.up, -1)
	var way := p.X.basis * Vector3(1, 0, 1)
	var R := Build.near(at.x, at.z, 2.6)
	for q in R:
		if q.K.corner == 2 and (q.X * Vector3(-1, q.K.up, -1)).distance_squared_to(at) < 0.02 and way.dot(q.X.basis * Vector3(1, 0, 1)) < -1.9:
			return R.any(func(s: Build.Piece) -> bool: return s.K.corner == 0 and s.K.fam in ["R", "r"] and across(s.X.basis.z, s.X * Fit.crest(s.K).origin, q))
	return false

## At which ends of it the ridge over a straight slope goes on round a corner of the house, over the peak of an outer corner there: 1 left, 2 right. It is cut to a mitre there (Fit.crest_shape).
static func bends(p: Build.Piece, R: Array[Build.Piece]) -> int:
	var o := 0
	var c := Fit.crest(p.K).origin
	if not R.any(func(q: Build.Piece) -> bool: return q.K.corner == 2 and across(p.X.basis.z, p.X * c, q)): return 0
	for q in R:
		if q.K.corner != 1: continue
		var l := p.inv * (q.X * Vector3(-1, q.K.up, -1)) - c
		if absf(l.y) < 0.14 and absf(l.z) < 0.14 and absf(absf(l.x) - p.K.dx) < 0.1: o |= 1 if l.x < 0.0 else 2
	return o

## At which ends of it the ridge over it stops on a hip: the peak of an outer corner is there, and it does not go on round the house (HIP_L, HIP_R).
static func _on_hip(p: Build.Piece, e: int, R: Array[Build.Piece]) -> int:
	var o := 0
	var c := Fit.crest(p.K).origin if p.K.fam != "I" else Vector3(p.K.ox, 0, 0)
	for q in R:
		if q.K.corner != 1: continue
		var l := p.inv * (q.X * Vector3(-1, q.K.up, -1)) - c
		if absf(l.y) < 0.2 and absf(l.z) < 0.2 and absf(absf(l.x) - p.K.dx - fill(e, 0 if l.x < 0.0 else 1)) < 0.1 and not under_ridge(q): o |= HIP_L if l.x < 0.0 else HIP_R
	return o

static func _ridge_ends(p: Build.Piece, e: float, w: float, R: Array[Build.Piece]) -> bool:
	var at := p.X * Vector3(e + w * 0.3, 0, 0)
	for q in R:
		if q != p and q.K.fam == "I" and absf(q.y - p.y) < 0.2 and absf((q.inv * at).z) < 0.3 and absf((q.inv * at).x) < q.K.dx + 0.05: return false
	return not _goes_on(p, at + Vector3(0, -0.1, 0), R) and not _full(p, at + Vector3(0, 0.3, 0), R) and not _full(p, p.X * Vector3(e, 0.7, 0), R)

# ---------------------------------------------------------------- what is drawn

## What the card is told of a piece: how its own shape bends (own, and its other slope's), and what is drawn besides: [mesh, where in its measure, lean, cutBox, and cutTop where there is one].
class Look:
	var own := Vector4.ZERO
	var half := Vector4.ZERO
	var more: Array = []

const NO_CUT := Vector4(-99, 99, -99, 99)

static func look(p: Build.Piece, e: int, crest: bool, U: Array[Vector4] = []) -> Look:
	var L := Look.new()
	var K := p.K
	var under_ := _told_below(K, U[4]) if U.size() > 4 else 0.0
	if e == 0 and not crest and under_ == 0.0: return L
	var pitch := Fit._pitch(K.k)
	var say := pitch + (10.0 if K.fam == "r" else 0.0)      # as the card is told it
	if K.fam == "I":
		for s: float in [-1.0, 1.0]:
			if e & (RIGHT if s > 0.0 else LEFT): _strip(L, Build.shape_of(p.k, p.v), Fit.stretch(K), K.ox + s * K.dx, s, Vector4(0, pitch, LIFT, s * 3.0), Vector2(-99, 99))
			var f := fill(e, 1 if s > 0.0 else 0)
			if f > 0.0: _over_joint(L, K, false, Fit.stretch(K), K.ox + s * K.dx, s, f, rise(e, 1 if s > 0.0 else 0))
			if e & (HIP_R if s > 0.0 else HIP_L): L.more.append([Fit.ridge_end(K, false), Transform3D(Basis.from_scale(Vector3(1, Fit.stretch(K).basis.y.y, Fit.stretch(K).basis.z.z)), Vector3(K.ox + s * (K.dx + f), rise(e, 1 if s > 0.0 else 0), 0)) * Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3.ZERO), Vector4.ZERO, NO_CUT])
		return L
	if K.corner == 1 or K.corner == 2:
		L.own = Vector4(1.0 if e & LOW else 0.0, pitch, under_, 4.0 if K.corner == 1 else 5.0) if e & LOW or under_ != 0.0 else Vector4.ZERO
		if K.corner == 1:
			if e & ARM: _arm(L, Transform3D.IDENTITY, -1.0, pitch)
			_pole(L, Transform3D.IDENTITY, -1.0 - fill(e, 0), 1.0 + 0.37, pitch)
			_pole(L, _foot_of(p, 1), -1.0 - 0.37, 1.0 + fill(e, 1), pitch)
		for i in 2:
			var s := -1.0 if (i == 0) == (K.corner == 1) else 1.0
			if fill(e, i) > 0.0: _strip(L, Build.shape_of(K.k.trim_suffix("O").trim_suffix("I")), _foot_of(p, i), s, s, Vector4(1.0 if e & LOW else 0.0, pitch, under_, 0), Vector2(-99, 99), fill(e, i), rise(e, i))
		for i in 2: if e & (OVER2 if i else OVER): L.more.append([Fit.crest_shape(K, p.id, Looks.turf(p.k, p.v)), _foot_of(p, i) * Transform3D(Basis.IDENTITY, Vector3(0, K.up, -1)), Vector4.ZERO, NO_CUT])
		return L
	var foot := K.s[0].z
	var x0 := K.ox - K.dx
	var x1 := K.ox + K.dx
	var low := K.k == "roofL"
	var tag := "S" if K.fam == "r" else "L" if low else ""
	var box := K.cut.box() if K.cut != null else NO_CUT
	var wind := "plain" if e & PLAIN else "wind"
	for i in (2 if K.corner == 3 else 1):
		var F := Transform3D.IDENTITY if i == 0 else Fit.other_half(K)
		var out := foot if e & (LOW2 if i else LOW) else 0.0
		var lean := Vector4(out, say, under_, 0)
		if i: L.half = lean if out > 0.0 else Vector4.ZERO
		else: L.own = lean if out > 0.0 or under_ != 0.0 else Vector4.ZERO
		var high := LIFT if e & TOP else 0.0
		for s: float in [-1.0, 1.0]:      # as this slope sees it: over the top left is right
			var side := s if i == 0 else -s
			var edge := x1 if s > 0.0 else x0
			var f := fill(e, 1 if side > 0.0 else 0)
			if f > 0.0: _strip(L, Build.shape_of(p.k, p.v), F, edge, s, Vector4(out, say, under_, 0), Vector2(K.s[2].z + 0.01 if e & WALLED else box.z, box.w), f, rise(e, 1 if side > 0.0 else 0))
			if not e & (RIGHT if side > 0.0 else LEFT): continue
			var under := U[1 if side > 0.0 else 0] if U.size() else WHOLE      # as far down as it is seen: into the thatch of the lower roof there
			var from := U[3 if side > 0.0 else 2].x if U.size() else -99.0
			_strip(L, Build.shape_of(p.k, p.v), F, edge, s, Vector4(out, say, high if high > 0.0 else under_, s), Vector2(maxf(box.z, from), box.w))
			L.more[-1].append(_in(under, L.more[-1][1]))
			var tip := F * Transform3D(Basis.IDENTITY, Vector3(edge + s * OUT, 0, 0))
			var board := wind + ("Foot" if e & (LAST2 if i else LAST) else "Up") + tag
			L.more.append([_facing(board, s), tip, Vector4(out, say, high, s * 2.0), Vector4(-99, 99, maxf(box.z, from), box.w), _in(under, tip)])
			if e & TOP:
				var peak := Fit.crest(K).origin
				var over := 0.052 if i or _second(p) else 0.0
				L.more.append([_facing(wind + ("TopL" if low else "Top"), s), tip * Transform3D(Basis.IDENTITY, Vector3(s * over, peak.y - (1.0 if low else 2.0), peak.z + 1.0)), Vector4(0, pitch, high, s * 6.0), NO_CUT])
		if out > 0.0:
			var a := x0 - (OUT + 0.05 if e & ((RIGHT if i else LEFT)) else 1.0 + FOOT if e & ROUND_L else fill(e, 1 if i else 0))
			var b := x1 + (OUT + 0.05 if e & ((LEFT if i else RIGHT)) else 1.0 + FOOT if e & ROUND_R else fill(e, 0 if i else 1))
			var at := F * Transform3D(Basis.IDENTITY, Vector3(0, 0, foot - 1.0))
			if K.askew:      # round the corners
				var f := Fit.stretch(K).basis.z.z
				at = Transform3D(Basis.from_scale(Vector3(1, f, f)), Vector3(0, 0, foot - f))
				if K.cut.sides.x < 98.0: b = 1.0 + K.cut.sides.y * 0.36 * f
				if K.cut.sides.z > -98.0: a = K.cut.sides.w * 0.36 * f - 1.0
			_pole(L, at, a, b, pitch)
			if e & (ARM2 if i else ARM): _arm(L, at, x0, pitch)
			if e & (ARM2_R if i else ARM_R): _arm(L, at, x1, pitch)
	if e & ROUND_R:
		L.more.append([Build.shape_of("roofTO" if Looks.turf(p.k, p.v) else "roofO", 0), Transform3D(Basis.IDENTITY, Vector3(x1, 0, foot - 1.0)), Vector4(1.0, 1.0, 0, 4.0) if e & LOW else Vector4.ZERO, Vector4(0, 99, 0, 99)])
	if e & FREE:
		var a := x0 - (OUT + 0.09 if e & LEFT else fill(e, 0))
		var b := x1 + (OUT + 0.09 if e & RIGHT else fill(e, 1))
		var h := 0.46 if K.k == "roofT" or Looks.turf(p.k, p.v) else 0.40      # so high that the thatch ends in it
		L.more.append([Shades.mesh("bayHead"), Transform3D(Basis.from_scale(Vector3((b - a) / 2.0, h / 0.155, 0.55)), Vector3((a + b) / 2.0, K.s[2].y - 0.07 + h / 2.0, K.s[2].z - (0.075 if low else 0.035))), Vector4.ZERO, NO_CUT])
	if crest:
		for s: float in [-1.0, 1.0]:
			if e & (RIGHT if s > 0.0 else LEFT): _strip(L, Fit.crest_shape(K, p.id, Looks.turf(p.k, p.v)), Transform3D(Basis.IDENTITY, Vector3(0, Fit.crest(K).origin.y, Fit.crest(K).origin.z)), K.ox + s * K.dx, s, Vector4(0, pitch, LIFT, s * 3.0), Vector2(-99, 99))
			var f := fill(e, 1 if s > 0.0 else 0)
			if f > 0.0: _over_joint(L, K, Looks.turf(p.k, p.v), Transform3D(Basis.IDENTITY, Fit.crest(K).origin * Vector3(0, 1, 1)), K.ox + s * K.dx, s, f, rise(e, 1 if s > 0.0 else 0))
			if e & (HIP_R if s > 0.0 else HIP_L): L.more.append([Fit.ridge_end(K, Looks.turf(p.k, p.v)), Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Fit.crest(K).origin + Vector3(s * (K.dx + f), rise(e, 1 if s > 0.0 else 0), 0)), Vector4.ZERO, NO_CUT])
	return L

## The outermost end of a shape once more, its own end at the tip. up: so much higher there.
static func _strip(L: Look, m: Mesh, F: Transform3D, edge: float, s: float, lean: Vector4, z: Vector2, out := OUT, up := 0.0) -> void:
	if up != 0.0: F = F * Transform3D(Basis(Vector3(1, s * up / out, 0), Vector3.UP, Vector3.BACK), Vector3(0, -edge * s * up / out, 0))
	L.more.append([m, Transform3D(Basis.IDENTITY, Vector3(edge + s * (out - 1.0), 0, 0)) * F if lean.w * lean.w > 8.0 else F * Transform3D(Basis.IDENTITY, Vector3(edge + s * (out - 1.0), 0, 0)), lean,
		Vector4(1.0 - out, 99, z.x, z.y) if s > 0.0 else Vector4(-99, out - 1.0, z.x, z.y)])

## A ridge's thatch over a joint: of the shape whose crossed sticks the cut does not go through, and a little longer where there is no other.
static func _over_joint(L: Look, K: Build.Kind, turf: bool, F: Transform3D, edge: float, s: float, out: float, up: float) -> void:
	var through := absf(out - 0.5) < 0.09
	if through and Fit._pitch(K.k) < 1.0: out = 0.6
	_strip(L, Fit.crest_shape(K, int(through), turf), F, edge, s, Vector4.ZERO, NO_JOINT, out, up)

const NO_JOINT := Vector2(-99, 99)

static func _pole(L: Look, F: Transform3D, a: float, b: float, pitch: float) -> void:
	L.more.append([Shades.mesh("eavePole"), F * Transform3D(Basis.from_scale(Vector3((b - a) / 2.0, 1, 1)), Vector3((a + b) / 2.0, -0.305 if pitch > 0.8 else -0.205, 1.33)), Vector4.ZERO, NO_CUT])

static func _arm(L: Look, F: Transform3D, x: float, pitch: float) -> void:
	L.more.append([Shades.mesh("eaveArm"), F * Transform3D(Basis.IDENTITY, Vector3(x, 0.09 if pitch > 0.8 else 0.19, 1.0)), Vector4.ZERO, NO_CUT])

## Of two slopes that meet, the one whose boards cross before the other's.
static func _second(p: Build.Piece) -> bool:
	var a := wrapf(p.a, 0.0, TAU)
	return a > 1.5 and a < 1.5 + PI

## A board that looks the other way: the same in a mirror.
static var _mirror := {}
static func _facing(n: String, s: float) -> ArrayMesh:
	if s > 0.0: return Shades.mesh(n)
	if _mirror.has(n): return _mirror[n]
	var a := Shades.mesh(n).surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in V.size():
		V[i].x = -V[i].x
		N[i].x = -N[i].x
	for i in range(0, I.size(), 3):
		var t := I[i]
		I[i] = I[i + 1]
		I[i + 1] = t
	a[Mesh.ARRAY_VERTEX] = V
	a[Mesh.ARRAY_NORMAL] = N
	a[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	_mirror[n] = m
	return m

## Whether something high that stands there would go up through what a roof leans out: a ship's post at a porch had its head in the wind-board (three judges, 2026-12-31).
static func through(K: Build.Kind, X: Transform3D) -> bool:
	var R := Build.near(X.origin.x, X.origin.z, 3.6).filter(func(q: Build.Piece) -> bool: return q.K.fam in FAMS and q.past != Vector4.ZERO)
	if R.is_empty(): return false
	for i in K.box_half.size():
		var b := K.box_inv[i].affine_inverse()
		var h := K.box_half[i]
		if b.origin.y + h.y < 1.9: continue
		for z: float in [-h.z, 0.0, h.z]: for x: float in [-h.x, h.x]:
			var w := X * (b * Vector3(x, h.y, z))
			for q: Build.Piece in R:
				var on := Build._over_the_edge(q, w)
				if on > -1e8 and w.y > on - 0.42 and w.y - 2.0 * h.y < on: return true
	return false

## How far past its own edges he can stand on it: left, right, below, below on the other side.
static func reach(e: int, corner := 0) -> Vector4:
	return Vector4(OUT if e & LEFT else 1.0 if e & ROUND_L else fill(e, 0) if corner != 2 else 0.0, OUT if e & RIGHT else 1.0 if e & ROUND_R else fill(e, 0 if corner == 2 else 1) if corner != 1 else 0.0, FOOT + 0.1 if e & LOW else 0.0, FOOT + 0.1 if e & LOW2 else 0.0)
