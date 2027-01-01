class_name Doings
extends RefCounted
## What people do: with their hands, on their knees, on a bench, with one another. The table is src/doings_of.gd (one row a doing); this is how a row is played: by Man.worker (`o.work`), over
## Man's own standing and stepping, so that no foot slides and what is held is truly in the fist. docs/state/figures.md, "What people do", has every name with what it needs.
##
## A row:
##   parts   {name: [seconds, keys]}: the pieces of the movement, each a track as in src/ways.gd (Body.track): a key says only what changes. `base` is said of all of them.
##   plan    [[part, least, most], ...]: how often each comes, gone through again and again with other numbers each time; least under 0: only now and then.
##   holds   {"R": thing, "L": thing}: what is in his fists meanwhile. A long haft led by both hands is said by where its end is: `T` in a key, see `_haft`.
##   shows   {part: {"R": [from, to]}}: that thing is only there between those places in the part (it was laid down, or taken up; several pairs may be said); {part: false}: none of what he holds.
##   also    {name: ["R" or "L", thing]}: something more in that fist, there only where `shows` names it.
##   mid     {name: {"thing", "size", "at": [x, y, z], "turned", "how", "in": {part: {...}}}}: what lies between his two palms; there only where `shows` names it. how: "upright" (tipped forward by the key `tilt`, degrees),
##           "along" (it turns with the line from palm to palm), "hang" (from the right one alone, straight down but for `tilt`; "hangL" from the left). `in` says it otherwise for a part. "ease": {part: [when it is all in his hands, when all at its place, [x, y, z]]}: taken up from there, or laid down. {"on": name}: it lies in that other one ("R", "L": on what he holds there).
##   bears   a name of DoingsOf.CARRY, or several: that he has about him meanwhile, a basket on the arm (its hands are the row's own); of several `shows` says which ("bears0", "bears1").
##   beside  [[thing, x, y, z, turned, size], ...]: what stands by him on the ground, from where he stands (x to his left, z before him).
##   lays    [[part, at, thing, [x, y, z], turned, size], ...]: what he leaves behind him there as that part comes to `at`: each time the next in the list, and it stays until he is at something else.
##   cords   [[from, to, thick, colour], ...]: a line, a thread; an end is ["R", x, y, z] in what the fist holds, ["L", ...], or [x, y, z] from where he stands; "low" for "R" or "L": the lower of the two hands; "by_R", "by_L": so far from that hand, x to his left, y up: what hangs from it.
##   look    where he looks, from where he stands; `eyes` {part: [x, y, z]}: another place in that part; [x, y, z] far before him: he looks up.
##   hafted  what is in his right hand is a long haft said by `T`: it goes through his fists as `a` says. `left`: [parts] in which the left hand has it (there `T` has no `a`). `down`: its working end is at the thumb.
##   like    another row: what is not said here is as there.
##   first   he begins at the beginning: the plan is done once and ends in its last part, which is said to come 999 times.
##   goes    he may walk meanwhile.
##   sits    "sit" (a seat 0.45 m high) or "sit_ground": legs and hips by that movement, chest and hands by the track.
##   hits    {part: at}: `o.hit` is called there, with the part's name.
##   puff    how hard he breathes; k, kh: how fast body and hands go into it.
##   more    a function of src/doings_of.gd called with (Man, At) once he is laid out: for what moves by itself.
##   far     he goes on with it however far off he is seen (see Man.NEAR): big movements only.
##
## Of o (Man.worker): `work` the name; `with` the Fig of whom he does it with (he follows that one's clock: two at one saw); `up` so much higher (or lower) than the table says is what his hands are at.
## He may walk meanwhile (spinning): then his hands and what they hold go on, his legs and back are his walk's.

const _D := PI / 180.0

## One person at one thing.
class At:
	var dt := 0.016
	var n := ""
	var row := {}
	var step := 0               ## where in the plan
	var left := 0               ## how many more times this part
	var part := ""
	var u := 0.0
	var secs := 1.0
	var hit := false
	var pace := 1.0
	var rnd := RandomNumberGenerator.new()
	var things := {}            ## what he holds, by its place on him
	var extra := {}             ## what else is in his hands and between them, by its name
	var laid: Array[Node3D] = []  ## what he has laid down
	var by: Array[Node3D] = []  ## what stands beside him
	var borne: Array[Node3D] = []  ## what he has about him (`bears`)
	var lines: Array[MeshInstance3D] = []
	var t := 0.0
	var up := 0.0
	var own := {}               ## for `more`

static var _made := {}


## A row with its tracks made, the first time somebody does it.
static func row(n: String) -> Dictionary:
	if _made.has(n): return _made[n]
	var r: Dictionary = of(n).duplicate()
	if r.has("like"):
		var P0: Dictionary = of(r.like).parts.merged(r.get("parts", {}), true)
		r = of(r.like).merged(r, true)
		r["parts"] = P0
	var P := {}
	for k: String in r.parts:
		var L: Array = r.parts[k]
		var T := track(r.get("base", {}), L[1])
		var both := false
		for v in T.v: both = both or (r.has("hafted") and absf(v[Body.UP].w) > 0.0 and absf(v[Body.UP].z) > 0.0)
		var over := 1.0      # whether the left has it above the right
		for v in T.v: if absf(v[Body.UP].w) > 0.0 and absf(v[Body.UP].z) > 0.0: over = signf(v[Body.UP].w - v[Body.UP].z)
		P[k] = [float(L[0]), T, both, over]
	r.parts = P
	_made[n] = r
	return r

## The rows of others beside those of DoingsOf (src/doings_of.gd): [{name: a row as there}, {name: a load as there}], laid here by whoever has them, once.
static var books: Array = []

static func has(n: String) -> bool:
	return DoingsOf.ALL.has(n) or books.any(func(b: Array) -> bool: return b[0].has(n))

static func has_load(n: String) -> bool:
	return DoingsOf.CARRY.has(n) or books.any(func(b: Array) -> bool: return b[1].has(n))

static func of(n: String) -> Dictionary:
	if DoingsOf.ALL.has(n): return DoingsOf.ALL[n]
	for b: Array in books: if b[0].has(n): return b[0][n]
	return {}

static func load_of(n: String) -> Dictionary:
	if DoingsOf.CARRY.has(n): return DoingsOf.CARRY[n]
	for b: Array in books: if b[1].has(n): return b[1][n]
	return {}

## Keys [when, pose] over what is said of all of them. T: a haft led by both hands.
static func track(base: Dictionary, keys: Array) -> Body.Track:
	var L := []
	var haft := {}
	var tilt := 0.0
	var slides: PackedFloat32Array = []
	for i in keys.size():
		var k: Dictionary = keys[i][1].duplicate()
		if i == 0:
			var b := base.duplicate()
			for n: String in ["R", "L", "T"]: if b.has(n) and k.has(n): k[n] = (b[n] as Dictionary).merged(k[n], true)
			k = b.merged(k, true)
		if k.has("T"):
			haft = haft.merged(k.T, true)
			_haft(k, haft)
			k.erase("T")
		if k.has("tilt"): tilt = float(k.tilt) * _D
		slides.append(haft.get("a", tilt))
		L.append([keys[i][0], k])
	var T := Body.track(L)
	for i in T.v.size():
		var up := T.v[i][Body.UP]
		up.z = slides[i]
		up.w = haft.get("b", 0.0)
		T.v[i][Body.UP] = up
	return T

## Both hands on a haft: `tip` where its working end is, `to` the way the haft goes from there (it need not be of any length), `a` and `b` how far up it the right and the left hand lie, `x` the way its
## edge points, `eR`, `eL` the elbows. `via` instead of `to`: a place it goes through. No `a`: the left alone has it. `down`: the right thumb points to the working end, as on a spear, and not to the top, as on a staff. No `b`: the left hand is free.
static func _haft(k: Dictionary, h: Dictionary) -> void:
	var tip := Body.v3(h.tip)
	var d := (Body.v3(h.via) - tip if h.has("via") else Body.v3(h.to)).normalized()
	var y := -d if h.get("down") else d
	if h.has("a"):
		var r := tip + d * float(h.a)
		k.R = {"p": [r.x, r.y, r.z], "y": [y.x, y.y, y.z], "x": h.get("x", [0, 0, 1]), "e": h.get("eR", [-0.7, -0.7, -0.3])}
	if h.has("b"):
		var l := tip + d * float(h.b)
		k.L = {"p": [l.x, l.y, l.z], "y": [y.x, y.y, y.z], "x": h.get("x", [0, 0, 1]), "e": h.get("eL", [0.7, -0.7, -0.3])}

# ---------------------------------------------------------------- played

## Asks of a man what the thing he does wants of him this frame. going: how fast he walks.
static func _holds(A: At) -> bool:
	for w: String in A.things: if not is_instance_valid(A.things[w]): return false      # his hand was emptied meanwhile, and he begins the same thing again
	return true

static func play(m: Man, n: String, dt: float, going: float, o: Dictionary) -> void:
	n = DoingsOf.OTHERWISE.get("%s %s" % [n, o.get("what", "")], n)
	var A: At = m.doing
	if A == null or A.n != n or not _holds(A):
		end(m)
		A = _begin(m, n, DoingsOf.WHAT.get(o.get("what", "basket"), "basket"))
	A.up = o.get("up", 0.0)
	if o.get("use"): A.own.use = o.use
	if o.get("with"): A.own["with"] = o["with"]
	var r := A.row
	A.t += dt
	A.dt = dt
	var lead: At = o["with"].man.doing if o.get("with") and o["with"].man else null
	if lead and (lead.row.get("with", lead.n) == n or r.get("with", "") == lead.n) and (o["with"] as Fig).get_instance_id() < m.f.get_instance_id():      # of the two one has the clock
		if lead.part != A.part: A.hit = false
		A.part = lead.part + "2" if r.parts.has(lead.part + "2") else lead.part if r.parts.has(lead.part) else r.plan[0][0]
		A.u = lead.u
		_strikes(A, o.get("hit", Callable()))
	else: _clock(A, dt, o.get("hit", Callable()))
	var P: Array = r.parts[A.part]
	var walks := going > 0.12
	var gently := _sets_off(m, A, P[1])
	m.track(P[1], A.u, r.get("k", 15.0) * gently, r.get("kh", 20.0) * gently, r.get("kin", 5.0), 0.0)
	if A.own.has("arm"): m.reach_l = A.own.arm
	m.pose.body = 0.0 if r.has("sits") or walks else 1.0
	m.pose.chest = 0.0 if walks else 1.0
	m.puff = r.get("puff", 1.1)
	var up: float = o.get("up", 0.0)
	m.body.kneels = -up
	m.bow += (fposmod(m._seed * 3.7, 1.0) - 0.5) * 0.06 - up * 0.5
	if r.has("sits") and not walks:
		m.clip = r.sits
		m.rate = 0.5
		m.rigid = true
	if o.get("who") == null and not walks:
		var e: Array = r.get("eyes", {}).get(A.part, r.get("look", [0, 0.8, 0.6]))
		if e[0] is Array:      # first here, then there
			var now: Array = e[0][1]
			for k: Array in e: if A.u >= k[0]: now = k[1]
			e = now
		m.look = m.p + Basis(Vector3.UP, m.yaw) * (Body.v3(e) + Vector3(0.10 * sin(A.t * 0.43), 0, 0.05 * sin(A.t * 0.31))) * m.f.size

## A new part may begin where the one before did not end (from leaning on the rake to raking): then his hands set off gently, instead of being there in a tenth of a second. How much of their quickness they have now.
static func _sets_off(m: Man, A: At, T: Body.Track) -> float:
	if A.own.get("was", A.part) != A.part:
		var far := 0.0
		for j: int in [Body.RP, Body.LP]:
			var d := m.body.cur[j] - T.v[0][j]
			far = maxf(far, Vector3(d.x, d.y, d.z).length())
		if far > 0.10: A.own.off = 0.0
	A.own.was = A.part
	if not A.own.has("off"): return 1.0
	A.own.off += A.dt / 0.5
	if A.own.off < 1.0: return maxf(0.02, A.own.off * A.own.off)
	A.own.erase("off")
	return 1.0

static func _begin(m: Man, n: String, what: Variant = "") -> At:
	var A := At.new()
	A.n = n
	A.row = row(n)
	A.rnd.seed = int(m._seed * 977.0) + hash(n)
	A.own.what = what
	A.pace = 0.92 + 0.16 * fposmod(m._seed * 1.7, 1.0)
	A.t = m._seed
	m.doing = A
	A.step = A.rnd.randi() % A.row.plan.size() - 1 if not A.row.has("first") else -1
	_next(A)
	A.left = A.rnd.randi_range(1, A.left)
	A.u = A.rnd.randf() * 0.9 if not A.row.has("first") else 0.0
	var hold: Dictionary = A.row.get("holds", {})
	for w: String in hold:
		var t := _thing(hold[w])
		if t: A.things[w] = m.f.hold(w, t)
	for b: Array in A.row.get("beside", []):
		var t := _thing(what if b[0] is String and b[0] == "what" else b[0])
		if t == null: t = Node3D.new()
		t.position = Vector3(b[1], b[2], b[3])
		t.rotation.y = b[4] * _D if b.size() > 4 else 0.0
		if b.size() > 5: t.scale = Vector3.ONE * float(b[5])
		m.f.add_child(t)
		A.by.append(t)
	for w: String in A.row.get("also", {}):
		var t := _thing(A.row.also[w][1])
		if t == null: continue
		m.f.place(A.row.also[w][0]).add_child(t)
		A.extra[w] = t
	for w: String in A.row.get("mid", {}):
		var q: Dictionary = A.row.mid[w]
		var t := _thing(what if q.thing is String and q.thing == "what" else q.thing)
		if t == null: continue
		(A.extra.get(q.on, A.things.get(q.on)) if q.has("on") else m.f).add_child(t)
		if q.has("on"): t.position = Body.v3(q.at)
		if q.has("on") and q.has("size"): t.scale = Vector3.ONE * float(q.size)
		A.extra[w] = t
	for c: Array in A.row.get("cords", []): A.lines.append(_line(m, c[2], c[3]))
	if A.row.has("bears"):
		var all: Array = A.row.bears if A.row.bears is Array else [A.row.bears]
		for b: String in all:
			A.borne.append(loaded(m, b))
			var c := load_of(b)
			if all.size() == 1 and c.has("L") and not A.row.base.has("L"): A.own.arm = Ways.led(c.L)
	return A

## A thing by its name, or by [name, size], or [name, size, place, turned (degrees)].
static func _thing(w: Variant) -> Node3D:
	if w is String:
		var o := Fig.thing(w)
		if w == "hornLantern" and o and Traces.burning(): o.material_override = Main.it.things.mats.lit      # its panes shine in the hand as well
		return o
	if w[0] is Array:
		var all := Node3D.new()
		for one: Array in w:
			var o := _thing(one)
			if o: all.add_child(o)
		return all
	if w[0] is String and w[0] == "any": return _thing(w[1 + randi() % (w.size() - 1)])
	var n := Node3D.new()
	var t := Fig.thing(w[0])
	if t == null: return n
	if w.size() > 1: t.scale = Body.v3(w[1]) if w[1] is Array else Vector3.ONE * float(w[1])
	if w.size() > 2: t.position = Body.v3(w[2])
	if w.size() > 3: t.rotation_degrees = Body.v3(w[3])
	n.add_child(t)
	return n

static func _strikes(A: At, hit: Callable) -> void:
	if A.hit or not A.row.get("hits", {}).has(A.part) or A.u < A.row.hits[A.part]: return
	A.hit = true
	if hit.is_valid():
		if hit.get_argument_count() > 0: hit.call(A.part)
		else: hit.call()

static func _clock(A: At, dt: float, hit: Callable) -> void:
	A.u += dt * A.pace / A.secs
	_strikes(A, hit)
	while A.u >= 1.0:
		A.u -= 1.0
		_next(A)

## What he lays down stays where it was laid, whatever he does then.
static func _lays(m: Man, A: At) -> void:
	var n := A.laid.size()
	var L: Array = A.row.lays
	if n >= L.size() or A.own.get("laid", false) or L[n][0] != A.part or A.u < L[n][1]: return
	A.own.laid = true
	var t := _thing(A.own.what if L[n][2] is String and L[n][2] == "what" else L[n][2])
	if t == null: t = Node3D.new()
	m.f.add_child(t)
	t.position = Body.v3(L[n][3]) + Vector3(0, A.up, 0)
	if L[n].size() > 4: t.rotation.y = L[n][4] * _D
	if L[n].size() > 5: t.scale = Vector3.ONE * float(L[n][5])
	var at := t.global_transform
	t.top_level = true
	t.global_transform = at
	A.laid.append(t)

static func _next(A: At) -> void:
	var r := A.row
	A.left -= 1
	var n := 0
	while A.left <= 0 and n < 20:
		n += 1
		A.step = (A.step + 1) % r.plan.size()
		A.left = A.rnd.randi_range(r.plan[A.step][1], r.plan[A.step][2])
	A.part = r.plan[A.step][0]
	A.hit = false
	A.own.erase("laid")
	A.secs = float(r.parts[A.part][0]) * (0.93 + 0.14 * A.rnd.randf())

## Once he is laid out: the haft slides through his fist, the cords go from hand to thing.
static func after(m: Man) -> void:
	var A: At = m.doing
	var near := not m.far
	for l in A.lines: l.visible = near
	var S: Variant = A.row.get("shows", {}).get(A.part)
	for w: String in A.things: (A.things[w] as Node3D).visible = S if S is bool else _shown(A, S, w, true)
	for w: String in A.extra: (A.extra[w] as Node3D).visible = near and _shown(A, S, w, false)
	if S is Dictionary or A.row.has("shows"): for i in A.row.get("beside", []).size(): A.by[i].visible = _shown(A, S, "by%d" % i, true)
	if A.row.has("lays"): _lays(m, A)
	for i in A.borne.size():
		A.borne[i].visible = _shown(A, S, "bears%d" % i, true)
		if A.borne[i].visible: _hung(m, A.borne[i])
	if not near: return
	if A.row.has("hafted") and A.things.has("R"): _hafted(m, A)
	for w: String in A.row.get("mid", {}):
		var t: Node3D = A.extra.get(w)
		if t and t.visible and not A.row.mid[w].has("on"): _between(m, A, t, w)
		elif A.own.has(w): A.own.erase(w)
	if A.row.has("more"): (A.row.more as Callable).call(m, A)
	if A.lines.size(): _cords_lie(m, A)

static func _cords_lie(m: Man, A: At) -> void:
	var S: Variant = A.row.get("shows", {}).get(A.part)
	var C: Array = A.row.cords
	for i in C.size():
		if not _shown(A, S, "cord%d" % i, not A.row.has("cords_shown")): A.lines[i].visible = false
		else: _draw(A.lines[i], _end(m, C[i][0]), _end(m, C[i][1]))

## A long haft lies where the work wants it, and goes through his fists: through both where both have it, else through the one, pointing the way it is said (a wrist that cannot bend so far gives a little, the
## haft does not: until this it was led by the right fist alone, and the scythe went wide of the grass by a foot).
static func _hafted(m: Man, A: At) -> void:
	var led: bool = A.part in A.row.get("left", [])
	var c := m.body.cur
	var F := m.f.global_transform.basis.orthonormalized()
	var q := c[Body.LQ if led else Body.RQ]
	var B := F * Basis(Quaternion(q.x, q.y, q.z, q.w).normalized())
	var y := B.y
	var at := m.f.place("L" if led else "R").global_position
	var up := c[Body.UP].w if led else c[Body.UP].z
	if led or A.row.get("down", false): y = -y      # his thumb is toward the working end
	var both: bool = A.row.parts[A.part][2]
	if both:
		var l := m.f.place("L").global_position - at
		if l.length() > 0.02: y = l.normalized() * float(A.row.parts[A.part][3])
	if A.own.get("both", both) != both: A.own.turns = [A.own.y, 0.0]      # the second hand comes to it, or leaves it: it turns over in a moment
	A.own.both = both
	if A.own.has("turns"):
		A.own.turns[1] += A.dt * 2.7
		if A.own.turns[1] >= 1.0: A.own.erase("turns")
		else: y = F * (A.own.turns[0] as Vector3).slerp(F.inverse() * y, smoothstep(0.0, 1.0, A.own.turns[1])).normalized()
	A.own.y = F.inverse() * y
	var x := (B.x - y * y.dot(B.x)).normalized()
	var T := Transform3D(Basis(x, y, x.cross(y)).scaled(Vector3.ONE * m.f.size), at - y * up * m.f.size)
	if A.own.get("led", led) != led:      # from the one hand to the other: it goes over in a moment, and does not jump
		A.own.from = m.f.global_transform.affine_inverse() * (A.own.haft as Transform3D)
		A.own.over = 0.0
	A.own.led = led
	if A.own.has("over"):
		A.own.over += A.dt * 1.5
		if A.own.over >= 1.0: A.own.erase("over")
		else: T = (m.f.global_transform * (A.own.from as Transform3D)).interpolate_with(T, smoothstep(0.0, 1.0, A.own.over))
	A.own.haft = T
	(A.things.R as Node3D).global_transform = T

static func _shown(A: At, S: Variant, w: String, else_: bool) -> bool:
	if not (S is Dictionary and S.has(w)): return else_
	if S[w] is bool: return S[w]
	for i in range(0, S[w].size(), 2): if A.u >= S[w][i] and A.u < S[w][i + 1]: return true
	return false

## Between his two palms, x from the right to the left one, or hanging from the right one.
static func _between(m: Man, A: At, t: Node3D, w: String) -> void:
	var q: Dictionary = A.row.mid[w]
	if q.has("in") and q["in"].has(A.part): q = q.merged(q["in"][A.part], true)
	var how: String = q.get("how", "upright")
	var a := m.f.to_local(m.f.place("R").global_position)
	var b := m.f.to_local(m.f.place("L").global_position)
	var B := Basis.IDENTITY
	if how == "hangL": a = b
	if not how.begins_with("hang"):
		var x := b - a if how == "along" else Vector3(b.x - a.x, 0, b.z - a.z)
		x = x.normalized() if x.length_squared() > 1e-6 else Vector3.RIGHT
		var z := x.cross(Vector3.UP).normalized()
		B = Basis(x, z.cross(x), z)
	if how != "along": B = B * Basis(Vector3.RIGHT, m.body.cur[Body.UP].z)
	B = B * Basis(Vector3.UP, float(q.get("turned", 0.0)) * _D)
	var T := Transform3D(B, (a if how.begins_with("hang") else (a + b) * 0.5) + B * Body.v3(q.get("at", [0, 0, 0])))
	var o: Dictionary = A.own.get(w, {"how": how, "over": 1.0})
	if o.how != how:      # taken otherwise: it goes over in a moment
		o.from = o.T
		o.over = 0.0
	o.how = how
	if o.over < 1.0:
		o.over = minf(1.0, o.over + A.dt * 3.0)
		T = (o.from as Transform3D).interpolate_with(T, smoothstep(0.0, 1.0, o.over))
	o.T = T
	A.own[w] = o
	var e: Array = q.get("ease", {}).get(A.part, [])
	if e.size():      # from where it stands to his hands, or from them to where it is laid, in no jump
		var g := smoothstep(float(e[0]), float(e[1]), A.u)
		if g > 0.0: T = T.interpolate_with(Transform3D(Basis.IDENTITY, Body.v3(e[2]) + Vector3(0, A.up, 0)), g)
	var k: Variant = q.get("size", 1.0)
	t.transform = Transform3D(T.basis.orthonormalized().scaled_local(Body.v3(k) if k is Array else Vector3.ONE * float(k)), T.origin)

## Who is some way off is posed only now and then (Man.paces, src/glide.gd), and what he holds goes as smoothly as he does: from where each thing was to where that pose will have it.
static func from_here(m: Man) -> void:
	m._way_on.clear()
	var A: At = m.doing
	var all: Array = []
	if A:
		all = A.extra.values() + A.by
		if A.row.has("hafted") and A.things.has("R"): all.append(A.things.R)
		for b in A.borne: if b.visible: _hangers(b, all)
	elif m._bag and has_load(m._load): _hangers(m._bag, all)
	for t: Node3D in all: if t.visible: m._way_on.append([t, t.transform, t.transform])

static func _hangers(bag: Node3D, all: Array) -> void:
	for o in bag.get_children(): if o.has_meta("from"): all.append(o)

static func to_here(m: Man) -> void:
	var still: Array = []
	for w: Array in m._way_on:
		if not is_instance_valid(w[0]) or w[0].is_queued_for_deletion() or not w[0].visible or w[0].transform.is_equal_approx(w[1]): still.append(w)
		else: w[2] = w[0].transform
	for w: Array in still: m._way_on.erase(w)

static func on(m: Man, u: float) -> void:
	for w: Array in m._way_on: if is_instance_valid(w[0]): (w[0] as Node3D).transform = (w[1] as Transform3D).interpolate_with(w[2], u)
	if m.doing and not m.far and m.doing.lines.size(): _cords_lie(m, m.doing)

static func _end(m: Man, e: Array) -> Vector3:
	if e[0] is String and m.doing.extra.has(e[0]): return m.doing.extra[e[0]].global_transform * Vector3(e[1], e[2], e[3])
	if e[0] is String and e[0] == "own": return (m.doing.own[e[1]] as Node3D).global_position if m.doing.own.has(e[1]) else m.p
	if e[0] is String and e[0] in ["by_R", "by_L"]: return m.f.place(e[0][3]).global_position + m.f.global_basis * Vector3(e[1], e[2], e[3])
	if e[0] is String and e[0] == "low":      # of his two hands the lower one: a rope he hauls at
		var r := m.f.place("R").global_transform
		var l := m.f.place("L").global_transform
		return (r if r.origin.y < l.origin.y else l) * Vector3(e[1], e[2], e[3])
	if e.size() == 4: return m.f.place(e[0]).global_transform * Vector3(e[1], e[2], e[3])
	return m.f.global_transform * Body.v3(e)

## He is at something else: what he held for it is gone.
static func end(m: Man) -> void:
	var A: At = m.doing
	if A == null: return
	for w: String in A.things: if is_instance_valid(A.things[w]) and m.f.held.get(w) == A.things[w]: m.f.hold(w, "")
	for w: String in A.extra: if is_instance_valid(A.extra[w]): A.extra[w].queue_free()
	for t in A.by + A.borne: t.queue_free()
	for t in A.laid: t.queue_free()
	for l in A.lines: l.queue_free()
	m.body.kneels = 0.0
	m.doing = null

# ---------------------------------------------------------------- what is carried from one place to another

## Taken up: DoingsOf.CARRY says what, where on him it lies and where his hands go. Gives back the node that is freed with it.
static func loaded(m: Man, n: String) -> Node3D:
	var c: Dictionary = load_of(n)
	var on := Node3D.new()
	var where: String = c.get("on", "")
	if where in GRIPS:
		_grips(m.f.S)
		m.f.place(where).add_child(on)
	elif where: m.f.place(where).add_child(on)
	else: m.f.add_child(on)
	on.position = Body.v3(c.get("at", [0, 0, 0]))
	if c.has("turned"): on.rotation_degrees = Body.v3(c.turned)
	for t: Variant in c.things:
		var o := _thing(t)
		if o: on.add_child(o)
	for w: Array in c.get("rolls", []):      # a wheel goes round as he goes
		var o := _thing(w[0])
		if o == null: continue
		o.position = Body.v3(w[1])
		o.set_meta("rolls", m.gait)
		on.add_child(o)
	for h: Array in c.get("hangs", []):      # they hang straight down whatever he does
		var o := _thing(h[0])
		if o == null: continue
		o.set_meta("from", Body.v3(h[1]))
		if h.size() > 2: o.set_meta("drop", h[2])
		if h.size() > 3: o.set_meta("size", h[3])
		on.add_child(o)
	if c.has("staff"):      # it goes to the ground with every other step
		var o := _thing(c.staff[0])
		o.position.y = -float(c.staff[1])
		m.f.place("R").add_child(o)
		on.tree_exiting.connect(o.queue_free)
	return on

## More places to hang things from: the yoke across his shoulders, a sack on the right one, a pack between his shoulder blades, a child at the breast, and what hangs from the crook of the left arm.
const GRIPS := {"yoke": ["Spine2", Vector3(0, 1.495, -0.055)], "shoulder": ["Spine2", Vector3(-0.145, 1.500, -0.02)], "pack": ["Spine2", Vector3(0, 1.345, -0.105)], "breast": ["Spine2", Vector3(0.03, 1.215, 0.225)], "armL": ["LeftForeArm", Vector3.ZERO]}
static func _grips(S: Fig.Src) -> void:
	if S.grips.has("yoke"): return
	for n: String in GRIPS:
		var b: int = S.at[GRIPS[n][0]]
		S.grips[n] = [b, S.whole[b].affine_inverse() * Transform3D(Basis.IDENTITY, GRIPS[n][1])] if n != "armL" else [b, Transform3D(Basis.IDENTITY, Vector3(0, 0.075, 0))]

static func carries(m: Man, v: float) -> void:
	var c: Dictionary = load_of(m._load)
	if c.has("R"): m.reach_r = Ways.led(c.R)
	if c.has("L"): m.reach_l = Ways.led(c.L)
	if v < 0.12 and not c.has("on"): m.pose = null
	if v > 0.12: m.bow = c.get("bow", m.bow)
	if c.has("staff"):
		m.reach_r = _staff(m, float(c.staff[1]), v)
		m.reach_r.p.x = float(c.R.p[0])
		m.reach_r.e = Body.v3(c.R.e)
	if not c.has("on") and not c.has("still"): m._bag.position.y = Body.v3(c.get("at", [0, 0, 0])).y + 0.016 * cos(m.gait * TAU * 2.0)

## A staff as he walks: set down before him with every other step, it stands where it stands while he goes past it, and is swung forward again. `l`: from its foot to his hand.
static func _staff(m: Man, l: float, v: float) -> Dictionary:
	if v < 0.12: return {"p": Vector3(0, l, 0.29), "y": Vector3(0, 1, 0.08), "x": Vector3(0, -0.08, 1), "k": 10.0}
	var way: float = float(m.pace.walk.v) * float(m.pace.walk.t)      # how far he comes in the two steps
	var u := fposmod(m.gait + 0.5, 1.0)
	var w := clampf((u - 0.42) / 0.58, 0.0, 1.0)
	var z := 0.60 - way * u if w <= 0.0 else lerpf(0.60 - way * 0.42, 0.60, smoothstep(0.0, 1.0, w))
	var hand := 0.27 + 0.14 * cos(TAU * (u + 0.02))
	var dz := clampf(hand - z, -l * 0.7, l * 0.7)
	var y := Vector3(0, sqrt(l * l - dz * dz), dz) / l
	return {"p": Vector3(0, y.y * l + 0.10 * sin(PI * w), hand), "y": y, "x": Vector3(0, -y.z, y.y), "k": 26.0}

## Once he is laid out: the pails hang down from the yoke's ends and swing a little with his step.
static func borne(m: Man) -> void:
	if not has_load(m._load): return
	var c: Dictionary = load_of(m._load)
	if c.has("hangs") or c.has("rolls"): _hung(m, m._bag)
	if c.has("lies"): _lies(m, m._bag, float(c.lies))

## A long haft over his right shoulder: from his fist it goes back over the shoulder, whatever the arm does, clear of his neck. `turn`: how it is rolled, degrees.
static func _lies(m: Man, bag: Node3D, turn: float) -> void:
	_grips(m.f.S)
	var F := m.f.global_transform.basis.orthonormalized()
	var at := m.f.place("R").global_position
	var y := (m.f.place("shoulder").global_position + F * Vector3(-0.045, 0.030, 0.0) * m.f.size - at).normalized()
	var x := (F.x - y * y.dot(F.x)).normalized()
	bag.global_transform = Transform3D((Basis(y, deg_to_rad(turn)) * Basis(x, y, x.cross(y))).scaled(Vector3.ONE * m.f.size), at)

static func _hung(m: Man, bag: Node3D) -> void:
	var F := m.f.global_transform
	for o: Node3D in bag.get_children():
		if o.has_meta("rolls"):      # once round while he takes two steps
			o.rotation.x = fposmod(o.rotation.x + (fposmod(m.gait - float(o.get_meta("rolls")) + 0.5, 1.0) - 0.5) * TAU, TAU)
			o.set_meta("rolls", m.gait)
		if not o.has_meta("from"): continue
		var from := bag.global_transform * (o.get_meta("from") as Vector3)
		var s := 0.05 * cos(m.gait * TAU + from.x) if m.go > 0.12 else 0.0
		var B := F.basis * Basis(Vector3.RIGHT, s) * Basis(Vector3.BACK, 0.5 * s)
		o.global_transform = Transform3D(B.scaled_local(Vector3.ONE * float(o.get_meta("size", 1.0))), from + B * Vector3(0, float(o.get_meta("drop", 0.0)), 0))

# ---------------------------------------------------------------- lines and threads

static func _line(m: Man, thick: float, colour: String) -> MeshInstance3D:
	var l := MeshInstance3D.new()
	l.top_level = true
	l.mesh = cord(thick, colour)
	l.material_override = Main.it.things.mats.held
	m.f.add_child(l)
	return l

static var _cords := {}
## A cord a metre long along y, three-sided: it is drawn out as it is laid (_draw).
static func cord(thick: float, colour: String) -> ArrayMesh:
	var k := "%s %s" % [thick, colour]
	if _cords.has(k): return _cords[k]
	var p := PackedVector3Array()
	var nr := PackedVector3Array()
	var c := PackedByteArray()
	var ix := PackedInt32Array()
	var col := Color(colour)
	for i in 2:
		for j in 3:
			var a := j * TAU / 3.0
			p.append(Vector3(cos(a) * thick, i, sin(a) * thick))
			nr.append(Vector3(cos(a), 0, sin(a)))
			c.append_array([col.r8, col.g8, col.b8, 0])
			if i: continue
			var q := j
			var r := (j + 1) % 3
			ix.append_array([q, r, q + 3, r, r + 3, q + 3])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p
	a[Mesh.ARRAY_NORMAL] = nr
	a[Mesh.ARRAY_CUSTOM0] = c
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	_cords[k] = m
	return m

## Laid from a to b.
static func _draw(l: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	var n := d.length()
	if n < 0.004:
		l.visible = false
		return
	l.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, d / n)) * Basis.from_scale(Vector3(1, n, 1)), a)
