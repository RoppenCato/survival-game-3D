class_name Hook
extends RefCounted
## A rope with a hook on it, thrown over a wall by somebody who wants in without being heard, or out again (docs/raid-3d.md, "Ways in"). He climbs hand over hand till his eyes are at the edge and hangs there
## as long as he likes; E or forward takes him over, back lets him down again. Who is struck on it loses his hold. Not with a chest in his arms, and nobody else goes by it: his fellows wait for the gate.

const THING := "hookRope"
const LONG := 11.0                ## metres of wall it reaches
const LOW := 2.0                  ## and what is lower than this he leaps or goes round
const UP := 1.35                  ## metres a second
const DOWN := 2.6
const EYES := 1.55                ## so far under the edge his feet are when he looks over it
const SILL := 1.3                 ## the lowest of a stone wall's battlements over the walk behind them
const HEMP := Color("8d7850")

static var on := {}               ## while he is on it: {how: throw, up, hang, back, over, down, t, foot, edge, far, land (Vector3), yaw, hp, rope, inner, hook}
static var _left: Array = []      ## ropes that are pulled in: [node, seconds]

static func start() -> void:
	let_go(false)
	for q: Array in _left: if is_instance_valid(q[0]): q[0].queue_free()
	_left = []

static func has() -> bool: return Play.count(THING) > 0

## The wall before him that a hook will hold on, and where he would come down: {c, u, r, top, land}, or null.
static func wall_at(p: Vector3, yaw: float) -> Variant:
	var at := Vector2(p.x, p.z)
	var best: Variant = null
	var m := 1.5
	for q: Array in RaidWall.runs:
		var c := Geometry2D.get_closest_point_to_segment(at, q[0], q[1])
		var r: float = q[3] if q.size() > 3 else 0.16
		var d := at.distance_to(c) - r
		if d >= m or d < 0.05 or q[2] - p.y < LOW or q[2] - p.y > LONG: continue
		var u := (c - at).normalized()
		if u.dot(Vector2(sin(yaw), cos(yaw))) < 0.5: continue
		var land: Variant = _comes_down(c, u, r, q[2])
		if land == null: continue
		m = d
		best = {"c": c, "u": u, "r": r, "top": q[2], "land": land}
	return best

## Free ground close under it on the other side, in the open.
static func _comes_down(c: Vector2, u: Vector2, r: float, top: float) -> Variant:
	if Wits.net == null: return null
	for d: float in [0.8, 1.2, 1.7, 2.3, 3.0]:
		var q := c + u * (r + d)
		if not Wits.net.is_free(q.x, q.y) or Houses.room_at(q.x, q.y) != null: continue
		var y := maxf(Land.height(q.x, q.y), Things.slab_at(q.x, q.y, top - 1.2))
		if y < -0.5 or top - y > LONG: return null
		return Vector3(q.x, y, q.y)
	return null

static func what(add: Callable, p: Vector3) -> void:
	var h: Hero = Main.it.hero
	if not on.is_empty() or not has() or h.heavy or not h.ground: return
	var w: Variant = wall_at(p, h.yaw)
	if w: add.call("Throw the hook up", w.c.x - w.u.x * w.r, p.y + 1.9, w.c.y - w.u.y * w.r, 1.4, throw.bind(w))

## While he hangs there: what E does.
static func asks() -> Variant:
	if on.is_empty() or on.how != "hang": return null
	return {"label": "Over the wall", "x": on.edge.x, "y": on.edge.y + 0.4, "z": on.edge.z, "go": over}

static func throw(w: Dictionary) -> void:
	var h: Hero = Main.it.hero
	var u: Vector2 = w.u
	var foot: Vector2 = w.c - u * (float(w.r) + 0.42)
	var edge: Vector2 = w.c - u * (float(w.r) + 0.02)
	var far: Vector2 = w.c + u * (float(w.r) + 0.30)
	on = {"how": "throw", "t": 0.0, "foot": Vector3(foot.x, h.p.y, foot.y), "edge": Vector3(edge.x, w.top + (SILL if w.r > 1.0 else 0.0), edge.y), "far": Vector3(far.x, w.top, far.y), "land": w.land, "yaw": atan2(u.x, u.y), "hp": Play.S.hp,
		"from": h.p, "rope": _rope(), "tail": null, "hook": _iron()}
	h.turn_to = on.yaw
	h.act("throwAxe", {"track": "throwAxe", "dur": 0.8, "hit": 0.5, "k": 14.0, "root": true})
	Snd.at("throw_axe", h.p + Vector3(0, 1.4, 0), 0.4, 0.8)
	_draw()

static func over() -> void:
	if on.is_empty() or on.how != "hang": return
	on.how = "over"
	on.t = 0.0

## Off it: down on his feet, or struck so that he falls from where he is.
static func let_go(falls: bool) -> void:
	if on.is_empty(): return
	var h: Hero = Main.it.hero
	h.fixed = null
	h.rung = false
	h.climbs = false
	h.v = Vector3.ZERO
	h.ground = not falls
	for k: String in ["rope", "tail", "hook"]: if on[k] != null: _left.append([on[k], 0.5])
	on = {}
	Play.wear()

static func tick(dt: float) -> void:
	for q: Array in _left.duplicate():
		q[1] -= dt
		if q[1] > 0.0: continue
		if is_instance_valid(q[0]): q[0].queue_free()
		_left.erase(q)
	if on.is_empty() or dt <= 0.0: return
	var h: Hero = Main.it.hero
	if h.down or Play.S.hp < on.hp - 0.01:
		let_go(true)
		return
	on.hp = Play.S.hp
	on.t += dt
	var ahead: float = Main.it.hands.k.w - Main.it.hands.k.s
	match on.how:
		"throw":
			if on.t < 0.95: return _draw()
			on.how = "up"
			on.tail = _rope()
			Play.wear()
			Snd.at("hit_iron", on.edge, 0.3, 1.3)
			Raid.noise(on.edge, "walk")
		"up":
			if ahead < 0.0: on.how = "back"
			else:
				h.p.y = minf(h.p.y + UP * dt, _high())
				if h.p.y >= _high() - 0.01: on.how = "hang"
		"hang":
			if ahead < 0.0: on.how = "back"
			elif ahead > 0.0 and on.t > 0.0 and Main.it.hands.k.w and not on.get("held", true): over()
			on.held = ahead > 0.0
		"back":
			h.p.y -= DOWN * dt
			if h.p.y <= on.foot.y + 0.01:
				h.p = on.foot
				Snd.say("land", 0.4)
				return let_go(false)
			if ahead > 0.0: on.how = "up"
		"over":
			var stone: bool = on.edge.y - on.far.y > 0.5
			var u := minf(1.0, on.t / (1.5 if stone else 0.9))
			var top: float = on.far.y
			var L := [[0.0, _high()], [0.28, on.edge.y + 0.35], [0.46, top], [0.8, top], [1.0, top - 1.2]] if stone else [[0.0, _high()], [0.5, top + 0.15], [1.0, top - 1.2]]
			for i in L.size() - 1:      # up on the edge, along the walk behind it if there is one, and down over the other side
				if u < L[i][0] or u > L[i + 1][0]: continue
				h.p.y = lerpf(L[i][1], L[i + 1][1], smoothstep(L[i][0], L[i + 1][0], u))
				break
			h.p.x = lerpf(on.foot.x, on.far.x, u)
			h.p.z = lerpf(on.foot.z, on.far.z, u)
			on.runs = stone and u > 0.42 and u < 0.84
			if u >= 1.0: on.how = "down"
		"down":
			h.p.y -= DOWN * dt
			var k := clampf(inverse_lerp(on.far.y - 1.2, on.land.y, h.p.y), 0.0, 1.0)
			h.p.x = lerpf(on.far.x, on.land.x, k)
			h.p.z = lerpf(on.far.z, on.land.z, k)
			if h.p.y <= on.land.y + 0.01:
				h.p = on.land
				Snd.say("land", 0.5)
				Raid.noise(h.p, "bent")
				return let_go(false)
	var turned: float = on.yaw + (PI if on.how == "down" else 0.0)      # his face to the wall, on either side of it
	var runs: bool = on.how == "over" and on.get("runs", false)
	h.climbs = not runs
	h.rung = not runs
	h.fixed = {"x": h.p.x, "y": h.p.y, "z": h.p.z, "yaw": lerp_angle(h.yaw, turned, 1.0 - exp(-9.0 * dt)), "tilt": 0.12 if runs else 0.4 if on.how == "over" else -0.12, "clip": "jog" if runs else "idle", "rate": 0.9 if runs else 0.5, "k": 14.0, "rope": true}
	_draw()

static func _high() -> float: return on.edge.y - EYES

# ---------------------------------------------------------------- how it looks

static func _rope() -> MeshInstance3D:
	var W := RaidWall.Wood.new()
	W.log(Vector3.ZERO, Vector3.UP, 0.021, 0.021, HEMP, 0.0, 6)
	return W.node()

static func _iron() -> MeshInstance3D:
	var W := RaidWall.Wood.new()
	var c := Color("4b4a4c")
	W.log(Vector3(0, -0.20, 0), Vector3(0, 0.04, 0), 0.016, 0.018, c, 0.0, 6)
	for i in 3:
		var u := Vector3(cos(i * TAU / 3.0), 0, sin(i * TAU / 3.0))
		W.log(Vector3(0, -0.18, 0), u * 0.10 + Vector3(0, -0.19, 0), 0.014, 0.013, c, 0.0, 6)
		W.log(u * 0.10 + Vector3(0, -0.19, 0), u * 0.13 + Vector3(0, -0.06, 0), 0.013, 0.006, c, 0.03, 6)
	return W.node()

static func _between(n: Node3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	var l := maxf(0.05, d.length())
	var u := d / l
	var s := u.cross(Vector3.RIGHT if absf(u.x) < 0.8 else Vector3.FORWARD).normalized()
	n.transform = Transform3D(Basis(s, u * l, s.cross(u)), a)

static func _draw() -> void:
	var h: Hero = Main.it.hero
	var over_edge: Vector3 = on.edge + (on.far - on.edge).normalized() * 0.16 + Vector3(0, 0.05, 0)
	if on.how == "throw":
		var u := clampf((on.t - 0.36) / 0.5, 0.0, 1.0)
		var hand := h.p + Vector3(sin(h.yaw) * 0.35, 1.5, cos(h.yaw) * 0.35)
		var at := hand.lerp(over_edge, u) + Vector3(0, sin(u * PI) * 1.1, 0)
		on.hook.position = at
		on.hook.rotation = Vector3(u * 7.0, on.yaw, 0)
		_between(on.rope, hand, at)
		return
	on.hook.position = over_edge
	on.hook.rotation = Vector3(-1.2, on.yaw, 0)
	var foot: Vector3 = on.foot + Vector3(sin(on.yaw), 0, cos(on.yaw)) * 0.2 + Vector3(0, 0.05, 0)
	var land: Vector3 = on.land + Vector3(0, 0.05, 0)
	var far: Vector3 = on.far + Vector3(0, 0.05, 0)
	if on.how == "over":      # it lies over the wall, down both its sides
		_between(on.rope, foot, over_edge)
		_between(on.tail, land, far)
		return
	var a: float = on.yaw + (PI if on.how == "down" else 0.0)
	var grip := h.p + Vector3(sin(a) * 0.36, 1.5, cos(a) * 0.36)
	_between(on.rope, grip, far if on.how == "down" else over_edge)
	_between(on.tail, land if on.how == "down" else foot, grip)
