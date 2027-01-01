class_name WaysideBoat
extends Rowers
## Ref and Halli in their boat off the shore (src/wayside.gd): the boat, the waves under her, the hand line and the stroke are those of the men met at sea (src/rowers.gd). She lies at a stone on a rope and swings a little;
## of an evening they take it in and row home, by `home` in wayside.json, lay her at their jetty (`berth`: x, z, yaw, and across from her to where one stands on the boards), step up one after the other and walk in to the village.

const ROPE := Vector3(0, 0.42, 2.18)      ## where it goes over her bow
const REACH := 5.0                        ## how near a point of the way home counts as come there

var m: Wayside.Meet
var way := PackedVector2Array()
var at_ := 0                              ## which point of it she makes for
var home := false
var rope: MeshInstance3D
var up := 0.0                             ## how far Halli has lifted his head, 0 to 1
var _wakes := 0.0                         ## seconds he still is awake
var in_ := false                          ## the oars are laid in along her
var _rests := true
var _hauls := 9.0                         ## seconds since they were laid in, or out
var lies := 0.0                           ## seconds she has lain at the jetty
var foot: Array[float] = [-1.0, -1.0]     ## seconds since each of them got up from his seat; under 0 he sits
const UP := [3.4, 0.8]                    ## when: Halli first, while Ref holds her to the boards
const STEP := [0.7, 1.7]                  ## he stands, and then he steps up on them
const SOLE := -0.02                       ## her bottom boards

func _ready() -> void:
	_make()
	rope = line.duplicate()
	rope.visibility_range_end = 70.0
	add_child(rope)

func _crew() -> void: pass                ## the two have names, and figures of their own

func at() -> Vector2: return Vector2(b.x, b.z)

func seen() -> bool: return Main.it.cam.is_position_in_frustum(body.global_position)

func comes(meet: Wayside.Meet) -> void:
	m = meet
	men = [m.v.who[0].fig, m.v.who[1].fig]
	home = false
	fishes = true
	_t = randf() * 40.0
	_near = 1e9
	_wakes = 0.0
	b = Hull.new(Boat.it._kind(), m.at.x, m.at.z, m.at.get("yaw", 0.0))
	body.visible = true
	line.visible = true
	basket.visible = false
	in_ = false
	_rests = true
	_hauls = 9.0
	lies = 0.0
	foot = [-1.0, -1.0]
	for c in catch_: c.visible = true
	for f in men:
		f.visible = true
		if f.man: (f.man as Man)._take("")
		Man.way_off(f.man)
	for q in m.v.who:
		q.st = "stay"
		q.load = ""
		q.path = PackedVector2Array()

func leaves() -> void:
	home = true
	fishes = false
	line.visible = false
	way = PackedVector2Array()
	at_ = 0
	for p: Array in m.at.get("home", []): if Vector2(p[0], p[1]).distance_to(at()) > REACH: way.append(Vector2(p[0], p[1]))

func gone() -> void:
	body.visible = false
	line.visible = false
	rope.visible = false
	wake.visible = false
	b.lie(false)
	for f in men: f.visible = false
	for q in m.v.who:
		q.d = 1e9
		q.solid[1] = -9999.0

## Both are up on the jetty, and go by themselves (Wayside._going).
func ashore() -> bool: return foot.min() > STEP[1]

func _rows(dt: float, p: Vector3, d: float) -> bool:
	var was := [oars[0].transform, oars[1].transform]
	var rest := fishes or in_
	if rest != _rests:
		_rests = rest
		_hauls = 0.0
	_hauls += dt
	var plain := fishes
	fishes = rest      # laid in, they lie as they do while she is at her stone
	var pulls := super(dt, p, d)
	fishes = plain
	if _hauls < 1.4:      # they are put out, or hauled in: neither at a blow
		var k := 1.0 - exp(-lerpf(3.0, 40.0, smoothstep(0.5, 1.4, _hauls)) * dt)
		for i in 2: oars[i].transform = (was[i] as Transform3D).interpolate_with(oars[i].transform, k)
	return pulls

func moves(dt: float, h: Hero) -> void:
	var p := h.p
	var d := m.d
	_t += dt
	var pulls := _rows(dt, p, d)
	_steer(dt, p, d)
	b.float_(dt)
	body.transform = b.at()
	_leaves_a_wake()
	_solid(d)
	var hears: bool = Play.talk != null and Play.talk.q in m.v.who
	if hears and (Play.talk.i > 0 or m.v.who[0] != Play.talk.q): _wakes = 6.0
	elif d < 11.0: _wakes = 3.0      # somebody is all but aboard
	_wakes = maxf(0.0, _wakes - dt)
	up = lerpf(up, 1.0 if _wakes > 0.0 or home else 0.0, 1.0 - exp(-2.2 * dt))
	if d < 200.0:
		var sees: Variant = p + Vector3(0, 0.75 if Play.S.aboard else 1.5, 0) if d < 34.0 or hears else null
		if foot[0] < 0.0: _sits(0, dt, d, sees, pulls)
		var lap := body.transform * (AFT + Vector3(0.10, 0.62, 0.62))      # his chin is on his chest while he does not sleep
		var out: Vector3 = sees if sees != null else body.transform * Vector3(0, 1.2, 3.0)
		if foot[1] < 0.0: _sits(1, dt, d, lap.lerp(lap + (out - lap).normalized() * 1.2, up), false)
	_ropes(d)
	if lies > 0.0: _lands(dt, h)
	for i in 2:
		if foot[i] >= 0.0: continue
		var q := m.v.who[i]
		var f := men[i]
		q.x = body.transform.origin.x if i == 0 else (body.transform * AFT).x
		q.z = body.transform.origin.z if i == 0 else (body.transform * AFT).z
		q.y = b.y
		q.yaw = b.yaw
		q.sits = true
		q.d = maxf(1.0, d - (m.K.talks - 3.0))      # a talk over the water is as near to him as one across a fire
		f.visible = d < 260.0

func _ropes(d: float) -> void:
	rope.visible = fishes and d < 70.0
	if not rope.visible: return
	var top := body.transform * ROPE
	var low := body.transform * (ROPE + Vector3(0.12, 0, 2.1))
	low.y = Waves.level(low.x, low.z) - 0.9
	var a := top - low
	rope.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, a.normalized())) * Basis.from_scale(Vector3(3.2, a.length(), 3.2)), (top + low) * 0.5)

func _steer(dt: float, p: Vector3, d: float) -> void:
	if not home:
		b.w = lerpf(b.w, 0.02 * sin(_t * 0.11), minf(1.0, dt))      # she swings a little at her rope, and stays
		b.yaw += b.w * dt
		return
	while at_ < way.size() and way[at_].distance_to(at()) < (REACH if at_ < way.size() - 1 else 2.6): at_ += 1
	var turns := 0.0
	if at_ < way.size(): turns = clampf(angle_difference(b.yaw, atan2(way[at_].x - b.x, way[at_].y - b.z)) * 0.6, -0.34, 0.34)
	else:
		var B: Array = m.at.get("berth", [])
		in_ = B.is_empty() or _taken(B)      # somebody lies there, or there is no jetty: they stay off it, with their oars in
		if in_:
			b.v *= exp(-1.0 * dt)
			b.w *= exp(-2.0 * dt)
		else:      # in beside the boards on the way she has, slower and slower, and the last of it hand over hand along them
			var u := Vector2(sin(B[2]), cos(B[2]))
			var off := Vector2(B[0], B[1]) - at()
			var left := off.dot(u)
			in_ = left < 5.0
			b.v = minf(b.v, 0.15 + maxf(0.0, left) * 0.36) if left > 0.05 else b.v * exp(-4.0 * dt)
			if in_ and left > 0.05: b.v = maxf(b.v, 0.15)
			var aside := (off - u * left) * (1.0 - exp(-0.55 * dt))
			b.x += aside.x
			b.z += aside.y
			turns = clampf(angle_difference(b.yaw, float(B[2]) + 0.012 * sin(_t * 0.4)) * 0.9, -0.34, 0.34)
			if left < 0.1 and off.length() < 0.35: lies += dt
	b.w = lerpf(b.w, turns, 1.0 - exp(-1.6 * dt))
	b.yaw += b.w * dt
	b.x += sin(b.yaw) * b.v * dt
	b.z += cos(b.yaw) * b.v * dt

## One of his own boats lies there.
static func _taken(B: Array) -> bool:
	var L: Array = [Boat.b] + Ship.all
	return L.any(func(o: Hull) -> bool: return o != null and Vector2(o.x - B[0], o.z - B[1]).length() < 2.6 + o.K.half.x)

## Up from their seats, over her side onto the boards, and in to the fire of the village. Ref has the fish with him.
func _lands(dt: float, h: Hero) -> void:
	var B: Array = m.at.berth
	for i in 2:
		var q := m.v.who[i]
		if foot[i] < 0.0 and lies < UP[i]: continue
		if foot[i] > STEP[1]:
			if q.fig.visible: Wayside.it._one(m, q, dt, h)
			continue
		foot[i] = maxf(0.0, foot[i]) + dt
		var from := body.transform * ((AFT if i == 1 else SEAT) * Vector3(1, 0, 1) + Vector3(0, SOLE, 0))
		var to := Vector3(from.x + B[3], 0, from.z + B[4])
		to.y = Things.slab_at(to.x, to.z, 2.0)
		if to.y < 0.0: to.y = Village.DECK
		var k := smoothstep(STEP[0], STEP[1], foot[i])
		var at3 := from.lerp(to, k)
		at3.y = lerpf(from.y, to.y, smoothstep(0.0, 0.55, k)) + 0.05 * sin(PI * k)
		q.x = at3.x
		q.z = at3.z
		q.y = at3.y
		q.level = at3.y
		q.sits = false
		q.yaw = lerp_angle(q.yaw if foot[i] > dt * 1.5 else Man.of(q.fig).yaw, atan2(B[3], B[4]), 1.0 - exp(-7.0 * dt))
		q.d = maxf(0.1, Vector2(h.p.x - q.x, h.p.z - q.z).length())
		q.fig.visible = q.d < Folk.SEEN
		if q.fig.visible: Man.worker(q, dt, h, {"v": 1.1 * smoothstep(0.0, 0.2, k) * (1.0 - smoothstep(0.85, 1.0, k)), "far": q.d > Man.NEAR, "rate": 1.0, "load": q.load, "held": true, "floor": func(_x: float, _z: float) -> float: return q.level})
		if foot[i] > STEP[1]: _sets_out(i, q)
		elif i == 0 and foot[0] > STEP[0] and catch_[0].visible:      # he takes the basket up with him
			for c in catch_: c.visible = false
			q.load = Acts.carries("basket")

## The way in: along the jetty and to where people sit of an evening, by the village's own ways if it is awake.
func _sets_out(i: int, q: Folk.Soul) -> void:
	var from := Vector2(q.x, q.z)
	var L := PackedVector2Array()
	var near: Dictionary = {}
	for p: Dictionary in Village.places: if p.get("pier") and (near.is_empty() or Vector2(p.pier.x, p.pier.z).distance_to(from) < Vector2(near.pier.x, near.pier.z).distance_to(from)): near = p
	if near:
		var root := Vector2(near.jetty.root[0], near.jetty.root[1]) if near.get("jetty") else from
		var mid := Vector2(near.focus[0], near.focus[1])
		var to := mid + (root - mid).normalized().rotated(0.5 * (i * 2 - 1)) * 3.4
		for o in Folk._places: if o.p == near and o.net and o.laid:
			var k := o.net.near(to.x, to.y, 3.0)
			if k >= 0: L = o.net.path(from, o.net.place(k))
		if L.is_empty(): L = PackedVector2Array([from, root, to])
	else: L = PackedVector2Array([from, from])
	q.path = L
	q.pi = 1
	q.spot = Folk._here(L[-1].x, L[-1].y, 0.0)
	q.st = "walk"
	q.t = 1e9
	q.talk = 0
	q.e.gait = 1.0
