class_name Man
extends RefCounted
## The other people's bodies: villagers, Arnor and the men with weapons move as the hero does, through src/body.gd: feet that stand and step, a chest that turns,
## a head that looks, hands led to a place. `fighter` picks a pose from what a man with a weapon is about (src/foe.gd), `worker` from what one of the village is at
## (src/folk.gd); the tables they go by are in src/ways.gd. For anything else of your own:
##
##   var m := Man.of(fig)
##   m.ask()                       # forgets what was asked last frame
##   m.p = Vector3(x, y, z); m.yaw = a; m.go = 1.4       # where he is, the way he faces, how fast he goes (m.side: aside)
##   m.clip = "listen"             # a movement instead of his own standing and going; m.pose, m.look, m.reach_r ... as below
##   m.tick(dt)                    # sets the figure where he is and lays it all on
## Further off he need not be posed in every picture: m.paces(every, ...) before a tick, and m.glide(...) in the pictures between (src/glide.gd).

const NEAR := 38.0               ## so far off he goes by his movements alone
const CLOAK := 25.0              ## so far off a cloak swings
static var cloaks := CLOAK       ## less in a throng (Folk): each costs a fifth of a millisecond
const GAITS := ["walk", "jog", "run"]

var f: Fig
var body: Body
var hang: Hang
var pace: Dictionary             ## of walk, jog and run: how fast the ground goes under a standing foot (v), and where in it the left foot is furthest before him (ph)

# ---- what is asked of him this frame
var p := Vector3.ZERO
var yaw := 0.0
var go := 0.0                    ## metres a second before him,
var side := 0.0                  ## and to his left
var floor_at := Callable()       ## the ground's height at (x, z); none: the land and what is built on it
var clip := ""                   ## a movement instead of his own
var rate := 1.0
var at := -1.0                   ## and where in it he stands, 0 to 1
var k := -1.0                    ## how fast he goes over into it
var pose: Body.Pose              ## a pose laid over it
var pose_k := 0.0                ## its own easing, when it is another than the pose's
var look: Variant = null         ## what he looks at (a Vector3), or nothing
var reach_r := {}                ## hands led (src/body.gd)
var reach_l := {}
var aside := false               ## his left hand goes there though his stroke has a place for it
var rigid := false               ## he sits, lies or falls: the figure as the movement has it
var lunge := false               ## his feet go with the blow
var tilt := 0.0
var roll := 0.0
var bow := 0.0                   ## bent forward
var nod := 0.0
var twist := 0.0
var pitch := 0.0
var spread := 0.0                ## his arms from his sides
var puff := 1.0                  ## how hard he breathes
var dy := 0.0
var feet := Vector3.ZERO         ## his feet set further out and up than his movement has them (src/body.gd): a seat lower than a bench
var far := false                 ## his movements alone will do
var laden := 1.0                 ## how freely the shield on his arm goes with him (Body.laden)

# ---- what goes on in him
var gait := 0.0
var life := 0.0
var _off := 0.0
var _leg := 0.0
var _lean := 0.0
var _wing := 0.0
var _v0 := 0.0
var _going := false
var _begun := false
var _apart := true
var _out := true                 ## his last tick laid no pose on him: he is not in the picture
var _shown := Body.Pose.new()
var _every := 0.0                ## (paces) so long until his next pose,
var _pic := 0.0                  ## and this picture's own time
var _owner := Vector3.INF        ## where he who moves him has him, and which way he faces
var _owner_yaw := 0.0
var _away := Vector3.ZERO        ## and how far from there his figure is: on his bed, on his knees
var _away_yaw := 0.0
var _bag_a := Transform3D()
var _bag_b := Transform3D()

static func of(fig: Fig) -> Man:
	return fig.man if fig.man else Man.new(fig)

func _init(fig: Fig) -> void:
	f = fig
	f.man = self
	f.top_level = true
	body = Body.new(f)
	f.body = body
	hang = Hang.new(f)
	hang.between = true
	hang.sleeve = 0.045
	hang.weight = 0.6
	pace = _paces(f.S)
	life = randf() * 100.0

static var _pace := {}
## Read out of the movements themselves, once for each file.
static func _paces(S: Fig.Src) -> Dictionary:
	if _pace.has(S.name): return _pace[S.name]
	var o := {}
	for n: String in GAITS:
		if not S.clips.has(n): continue
		var c: Fig.Clip = S.clips[n]
		var N := 48
		var L: Array[Vector2] = []
		var low := 1e9
		for i in N:
			var j := int(i / float(N) * (c.n - 1)) * S.own
			var t := Transform3D(_turn(c.q[j]), c.p[int(i / float(N) * (c.n - 1))])
			for b in [Body.L_THIGH, Body.L_SHIN, Body.L_FOOT]: t = t * Transform3D(_turn(c.q[j + b]), S.rest[b].origin)
			L.append(Vector2(t.origin.y, t.origin.z))
			low = minf(low, t.origin.y)
		var best := 0
		var v := 0.0
		var m := 0
		for i in N:
			if L[i].y > L[best].y: best = i
			var b := L[(i + 1) % N]
			if L[i].x < low + 0.03 and b.x < low + 0.03 and b.y < L[i].y:
				v += (L[i].y - b.y) * N / c.t
				m += 1
		o[n] = {"ph": best / float(N), "v": v / m if m else 1.4, "t": c.t}
	_pace[S.name] = o
	return o

static func _turn(v: Vector4) -> Basis:
	return Basis(Quaternion(v.x, v.y, v.z, v.w).normalized())

## The ground others than a village's own stand on.
static func ground(x: float, z: float) -> float:
	return Land.height(x, z)

func ask() -> void:
	go = 0.0
	side = 0.0
	clip = ""
	rate = 1.0
	at = -1.0
	k = -1.0
	pose = null
	pose_k = 0.0
	look = null
	reach_r = {}
	reach_l = {}
	aside = false
	rigid = false
	lunge = false
	tilt = 0.0
	roll = 0.0
	bow = 0.0
	nod = 0.0
	twist = 0.0
	pitch = 0.0
	spread = 0.0
	puff = 1.0
	dy = 0.0
	feet = Vector3.ZERO
	far = false
	laden = 1.0

## A stroke at u of it, as the pose asked for.
func track(T: Body.Track, u: float, kb: float, kh: float, kin: float, head := -1.0) -> void:
	var P := _shown
	P.track = T
	P.u = u
	P.k = kb
	P.kh = kh
	P.kin = kin
	P.head = 1.0 if T.has_hd else head
	pose = P
	pose_k = 0.0

## His next tick is one of few, and the one after comes in `every` seconds: he is posed for that moment, and is on his way there until then. dt: this picture's own time; at_, yaw_: where his owner has him now.
func paces(every: float, dt: float, at_: Vector3, yaw_: float) -> void:
	_every = every
	_pic = dt
	_owner = at_
	_owner_yaw = yaw_

func tick(dt: float) -> void:
	if _owner == Vector3.INF:
		_tick(dt)
		_has()
		if f.glide: f.glide.there()
		return
	var here := _owner
	_owner = Vector3.INF
	if f.glide == null: f.glide = Glide.new(f)
	var G := f.glide
	var on := _every > 0.0 and not _out
	var was := lerpf(G.off, G.to, G.u)
	var bag := _bag
	G.swings = _swings or not far
	if on: G.from_here()
	_way_on.clear()
	if on and not far: Doings.from_here(self)
	if bag: _bag_a = bag.transform
	# where his feet will be then
	var lead := (Vector3(sin(yaw), 0, cos(yaw)) * go + Vector3(cos(yaw), 0, -sin(yaw)) * side) * _every
	p += lead
	_tick(dt)
	_has()
	p -= lead
	_away = p - here
	_away_yaw = angle_difference(_owner_yaw, yaw)
	G.to = _off
	G.off = was if on else _off
	if bag != _bag and _bag: _bag_a = _bag.transform
	if _bag: _bag_b = _bag.transform
	if on and not _out: G.to_here(_every, _pic)
	else: G.there()
	if _way_on.size(): Doings.to_here(self)
	_stand(here, _owner_yaw)

## A picture between two of his poses: he is where he is by now, and his limbs are that much further on their way.
func glide(dt: float, at_: Vector3, yaw_: float) -> void:
	if f.glide: f.glide.on(dt)
	_stand(at_, yaw_)

func _stand(at_: Vector3, yaw_: float) -> void:
	var G := f.glide
	var to := at_ + _away
	var a := yaw_ + _away_yaw + (lerpf(G.off, G.to, G.u) if G else _off)
	if f.position != to: f.position = to      # not "about the same": at 400 m from the middle of the map that is 4 mm, the step of a picture
	if absf(f.rotation.y - a) > 1e-4: f.rotation = Vector3(tilt, a, roll)
	if _out or G == null or G.u >= 1.0 and G.go.is_empty(): return
	# what lies in his hands and hangs on none
	if far and _staff and _staff.visible: _plants()
	if _bag: _bag.transform = _bag_a.interpolate_with(_bag_b, G.u)
	if _hay and _hay.visible: _hay_lies()
	if _string and _string.visible: _show_string(true)
	if doing or _way_on.size(): Doings.on(self, G.u)

## What he is at and what he bears lie as this pose has his hands (src/doings.gd).
func _has() -> void:
	if doing: Doings.after(self)
	elif _load and _bag: Doings.borne(self)

func _tick(dt: float) -> void:
	life += dt
	if not _begun:   # he is there from the first picture on, not on his way from how he was made
		_begun = true
		_tick(1.0)
		_tick(1.0)
	var v := Vector2(go, side).length()
	# the way his legs go beside the way he faces: the hips take what they can of it, the legs the rest; and backwards they go backwards
	var a := atan2(side, go) if v > 0.12 else 0.0
	var back := absf(a) > 1.8
	if back: a = wrapf(a + PI, -PI, PI)
	var off := clampf(a, -0.785, 0.785)
	_off = Hero.toward(_off, off, 9.0, dt)
	_leg = Hero.toward(_leg, a - off, 9.0, dt)
	var push := clampf((go - _v0) / maxf(dt, 1e-4), -14.0, 14.0)
	_v0 = go
	_lean = Hero.toward(_lean, 0.0 if rigid else clampf(push * 0.010 + (0.08 if go > 4.0 else 0.0), -0.12, 0.2), 6.0, dt)
	f.position = p
	f.rotation = Vector3(tilt, yaw + _off, roll)
	# his movements
	var n := clip
	var r := rate
	if n == "":
		n = "idle" if v < 0.15 else "walk" if v < 2.5 or not pace.has("jog") else "jog" if v < 4.7 or not pace.has("run") else "run"
		r = 0.8 if n == "idle" else v / (float(pace[n].v) * f.size) * (-1.0 if back else 1.0)
	var L := f.low
	var stepping: bool = clip == "" and pace.has(n)
	if stepping:
		if not _going: gait = 0.5 if back else 0.28
		gait = fposmod(gait + r * dt / float(pace[n].t), 1.0)
	_going = stepping
	L.mix(n, r, dt, k if k > 0.0 else 9.0 if stepping else 6.0)
	for x in L.live:   # one clock for the steps, so that one gait passes into another on the same foot
		if pace.has(x.clip.name): x.set_part(fposmod(gait + float(pace[x.clip.name].ph), 1.0))
	if at >= 0.0 and L.act(n): L.act(n).set_part(at)
	L.advance(dt)
	f.pale(dt)
	if f.parts.has("cloak"): _off_at_night()
	if not f.seen():
		_apart = true
		_out = true
		return
	_out = false
	f.sample()
	if f.parts.has("cloak") and stepping: _quiet_arms(0.7)
	if far:
		_apart = true
		if _staff: _plants()
		if _swings: _cloak(dt, false)
		f.over = false
		f.write()
		return
	var B := body
	if _apart:   # he has been without: his feet start where they are
		_apart = false
		if _staff: _staff.transform = Transform3D(Basis.IDENTITY, Vector3(0, _foot, 0))
		B.planted = 0.0
		B.foot_l.away = true
		B.foot_r.away = true
	f.over = true
	var still := v < 0.15 and not rigid
	_wing = Hero.toward(_wing, spread, 14.0, dt)
	B.clear()
	B.take(pose)
	if pose_k > 0.0: B.k = pose_k
	B.real = dt
	B.yaw = yaw
	B.off = _off
	B.leg = 0.0 if rigid else _leg
	B.stand = (still or lunge) and not rigid
	B.rigid = rigid
	B.calm = still and pose == null and n == "idle"
	B.still = still
	B.quick = 1.0 if lunge else 0.0
	B.lean = _lean + bow
	B.nod = nod
	B.look = look
	B.twist = twist
	B.pitch = pitch
	B.out = 8.0
	B.puff = puff
	B.poise = 1.0 if still and pose and pose.sway else 0.0
	B.wing = _wing
	B.dy = dy
	B.feet = feet
	B.gait = gait
	if stepping:
		B.step = n
		B.step_u = fposmod(gait + float(pace[n].ph), 1.0)
		if f.parts.has("cloak"): B.arms = 0.3
	B.one_hand = not f.held.has("arm")
	B.empty_l = B.one_hand and not f.held.has("L") and reach_l.is_empty()
	B.laden = 0.0 if B.one_hand else laden
	B.reach_r = reach_r
	B.reach_l = reach_l
	B.busy_l = aside
	if not rigid: B.floor_at = floor_at if floor_at.is_valid() else ground
	B.tick(dt)
	f.write()
	var eye := f.global_position.distance_squared_to(Fig.eye)
	if eye < 200.0: hang.swing_hair(dt)
	if f.parts.has("cloak"): _cloak(dt, eye < cloaks * cloaks)

## Under a cloak the arms swing less as he goes: k of the way to where they hang in the middle of a step.
func _quiet_arms(k_: float) -> void: quiet(f, k_)

static func quiet(fig: Fig, k_: float) -> void:
	for i: int in [Body.L_ARM, Body.L_FORE, Body.R_ARM, Body.R_FORE]:
		fig.q[i] = fig.q[i].slerp(_hung(fig.S)[i], k_)

static var _hangs := {}
static func _hung(S: Fig.Src) -> Dictionary:
	if _hangs.has(S.name): return _hangs[S.name]
	var c: Fig.Clip = S.clips.walk
	var o := {}
	for i: int in [Body.L_ARM, Body.L_FORE, Body.R_ARM, Body.R_FORE]:
		var m := Vector4()
		for j in c.n:
			var v := c.q[j * S.own + i]
			m += v if v.dot(c.q[i]) >= 0.0 else -v
		o[i] = _turn(m.normalized()).get_rotation_quaternion()
	_hangs[S.name] = o
	return o

var _swings := false
var _since := 0.0

## What he sits on, for his cloak: the village's log he is at, or one that lies across his way (Things "logSeat": 1.13 by 0.4).
func _seat() -> Array[Vector3]:
	var mid := p + Vector3(0, 0.33, 0)
	var a := yaw
	for l: Dictionary in Village.seats:
		if Vector2(l.x - p.x, l.z - p.z).length() > 0.5: continue
		mid = Vector3(l.x, mid.y, l.z)
		a = l.a if cos(l.a - yaw) > 0.0 else l.a + PI
	return [mid, Vector3(cos(a), 0, -sin(a)) * 0.56, Vector3(-sin(a), 0, -cos(a)) * 0.2]

## Nobody sleeps in his cloak.
func _off_at_night() -> void:
	for n: String in ["cloak", "cloak_trim"]:
		if f.parts.has(n): (f.parts[n] as MeshInstance3D).visible = clip != "lie"

## A villager's cloak of wool: near the eye it swings as the hero's does, further off it stands as it was made.
func _cloak(dt: float, near: bool) -> void:
	if near:
		_since += dt        # 0.2 ms each time: at more than 90 frames a second every other one is enough
		if _since < 0.011 and _swings: return
		if clip == "sit": hang.seat = _seat()
		else: hang.seat.clear()
		hang.swing_cape(_since, false)
		_since = 0.0
	elif _swings: hang.still_capes()
	_swings = near

# ---------------------------------------------------------------- a man who fights

const DRAW := [0.60, 1.0]        ## the part of the drawing in which the string comes back

var _arms := ""                  ## what he carries
var _pull := 0.0                 ## the bow's string, 0 to 1
var _string: Node3D

static func _carries(K: Dictionary) -> String:
	if K.get("shoots"): return "bow"
	if K.arms.has("L"): return "twin"
	var n: String = K.arms.get("R", "")
	return "spear" if n.containsn("spear") else "club" if n.containsn("club") or n.containsn("cudgel") else "axe" if n.containsn("axe") else "sword"

## b: a man of src/foe.gd (or whatever has p, yaw, v, sv, d, alive, K, a, st, t, wt, up, gave, one, calm()); h: whom he fights, the hero or another man.
static func fighter(b: Variant, dt: float, h: Variant, floor_ := Callable()) -> void:
	if b is Foe and b.alive and b.brain and b.brain.plays(dt): return      # at home, about his own things (hird_home.gd)
	var m := of(b.fig)
	var K: Dictionary = b.K
	if m._arms == "": m._arms = _carries(K)
	var w := m._arms
	var shield: bool = K.arms.has("arm")
	m.ask()
	m.p = b.position if b is Node3D else b.p
	m.yaw = b.yaw + b._on_a + b._slip_a if b is Foe else b.yaw
	m.floor_at = floor_ if floor_.is_valid() else Paws.stage
	m.far = b.d > ((14.0 if b.td > 4.0 or not b.him is Hero else 20.0) if b.brain and Beasts.list.size() > 24 else NEAR) and not b.held      # in a raid with fifty men sooner
	var o: Dictionary = b.one
	if not b.alive:
		if m._string: m._string.visible = false
		var u: float = clampf(o.t / o.d, 0.0, 1.0) if o else 1.0
		m.clip = "death"
		m.at = 0.02 + 0.97 * (1.0 - pow(1.0 - u, 1.35))   # the first half quicker than the last
		m.k = 16.0
		m.rigid = true
		m.tilt = b.get("_pit") if b.get("_pit") != null else 0.0
		m.tick(dt)
		return
	m.go = b.v
	m.side = b.sv
	var calm: bool = b.calm() and b.up <= 0.0      # in a shield wall the shield is up before anybody is there to fight
	var A: Dictionary = b.a
	var wind: bool = b.st == "wind" and not A.is_empty()
	var hit: bool = b.st == "strike" and not A.is_empty()
	var struck: bool = not o.is_empty() and o.n == "hit"
	var moving := Vector2(m.go, m.side).length()
	var fast := moving > 3.4
	if not b.calm() and not h.down: m.look = h.p + Vector3(0, 1.45, 0)
	if not calm: m.laden = 0.7
	m.puff = 1.0 if calm else 2.6 if w == "twin" else 1.7
	if struck: m._struck(o)
	elif (wind or hit) and A.get("shot"): m._shoot(b, h, wind)
	elif wind or hit: m._strike(b, h, wind)
	elif b.up > 0.0:
		m.pose = Ways.WALL if shield else Ways.STAND[w]
		if shield and b.gave > 0.0:
			m.reach_l = Strokes.board_at(Strokes.BLOCK, 1.0 - b.gave / 0.30, 6.0)
			m.reach_l.p.y += Ways.LIFT
			m.reach_l.k = 80.0
			m.pose = Strokes.without(Ways.WALL, "L")
	elif b.st == "rest" and not calm:
		m.pose = Ways.STAND.spent if b.t > 0.32 and w != "bow" else Ways.STAND[w]
		m.puff = 2.8
	elif not calm and not fast: m.pose = Ways.STAND[w]
	if m.pose and not m.pose.track and not m.pose.by_q and not shield and w in ["sword", "axe", "spear"]: m.pose = Ways.bare(m.pose)
	# as he goes his hands go with his steps
	if calm or fast and not wind and not hit and not struck and b.up <= 0.0: m._carry(w, shield, calm and not fast, moving)
	if w == "bow" and not (wind and A.get("shot")): m._pull = 0.0
	# struck, he gives a little and springs back
	var sq: float = b.get("sq") if b.get("sq") else 0.0
	m.f.scale = Vector3(1.0 + 0.07 * sq, 1.0 - 0.11 * sq, 1.0 + 0.07 * sq) * m.f.size
	if b is Foe and b.brain: b.brain.pose(m, dt)
	m.tick(dt)
	if w == "bow": m._show_string(b.d < 60.0)

func _struck(o: Dictionary) -> void:
	var u := clampf(o.t / o.d, 0.0, 1.0)
	var hard: bool = o.d >= 0.45
	track(Ways.REEL if hard else Ways.JAR, u if hard else minf(1.0, u * 0.9), 40.0, 38.0, 44.0)
	puff = 3.0
	if hard: spread = 0.4 * (1.0 - u)

## A blow with what he has in his hand: gathered quickly, held a moment, sinking a little before it goes; then through.
func _strike(b: Variant, h: Variant, wind: bool) -> void:
	var A: Dictionary = b.a
	var T := Ways.stroke(A, _arms)
	var link: bool = true if A.get("link") else false
	var heavy: bool = true if A.get("heavy") else false
	if f.held.has("arm") and not A.get("bash"):      # the shield is out of the way from the moment he draws back: this is when he can be struck, and it is seen
		aside = true
		reach_l = Ways.WIDE if wind else Ways.AWAY
	if wind:
		var u := clampf(1.0 - b.t / b.wt, 0.0, 1.0)
		track(T, 0.02 * u, 24.0 if link else 12.0, 26.0 if link else 13.0, 26.0 if link else 13.0)
		if link: return
		dy = -0.035 * smoothstep(0.45, 0.85, u) * (1.6 if heavy else 1.0)
		if _arms != "club" and not heavy: twist = -0.10 * smoothstep(0.0, 1.0, u * 1.6)
	else:
		var u := clampf(1.0 - b.t / A.dur, 0.0, 1.0)
		var meets := 0.33
		track(T, meets * pow(u / A.hit, 1.2) if u < A.hit else meets + (1.0 - meets) * pow((u - A.hit) / (1.0 - A.hit), 0.85), 62.0, 74.0, 52.0)
		lunge = go < 3.4
		pitch = -clampf(atan2(p.y + 1.22 - (h.p.y + 1.15), 1.2), -0.3, 0.3)

## The bow: the string comes back with the drawing, the arrow goes with the fingers.
func _shoot(b: Variant, h: Variant, wind: bool) -> void:
	var u := clampf(1.0 - b.t / (b.wt if wind else b.a.dur), 0.0, 1.0)
	var q := smoothstep(0.0, 1.0, u * 1.18) if wind else 1.0
	clip = "bow_draw" if wind else "bow_shoot"
	at = lerpf(DRAW[0], DRAW[1], q) if wind else 0.1 + 0.8 * u
	k = 10.0 if wind else 22.0
	pitch = clampf(atan2(h.p.y + 1.2 - p.y - 1.45, maxf(3.0, b.td if b is Foe else b.d)) + (b.td if b is Foe else b.d) * 0.004, -0.4, 0.4)
	var a := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	if wind and q > 0.2:
		var d: Vector3 = f.place("L").global_position - f.place("R").global_position
		if d.length_squared() > 0.01: a = d.normalized()
	reach_l = {"w": true, "x": a, "y": Vector3(-a.x * a.y + 0.16 * cos(yaw), 1.0 - a.y * a.y, -a.z * a.y - 0.16 * sin(yaw)), "k": 20.0}
	pose = _archer(f.S)
	_pull = q if wind else 0.0

static var _archers := {}
## His chest as the drawn movement has it, for his aim to turn.
static func _archer(S: Fig.Src) -> Body.Pose:
	if _archers.has(S.name): return _archers[S.name]
	var c: Fig.Clip = S.clips.bow_draw
	var j := int((c.n - 1) * 0.9) * S.own
	var q := Quaternion()
	for i: int in [Body.HIPS, Body.SPINE, Body.SPINE1, Body.SPINE2]: q = q * _turn(c.q[j + i]).get_rotation_quaternion()
	var P := Strokes.archer((q * S.whole[Body.SPINE2].basis.get_rotation_quaternion().inverse()).normalized(), 11.0)
	P.v = Ways.STAND.bow.v
	P.k = 24.0
	_archers[S.name] = P
	return P

func _carry(w: String, shield: bool, easy: bool, moving: float) -> void:
	pose = null
	var W: Dictionary = Ways.EASY_WITH if easy else Ways.RUN
	var s := 1.0 if moving > 0.3 else 0.0
	if shield: reach_l = W.arm
	if w == "bow": reach_l = _bobbing(W.bow, s)
	elif w == "twin":
		reach_r = Ways.RUN.axe
		reach_l = Ways.RUN.axeL
	else: reach_r = _bobbing(W[w], s) if W[w].has("bob") else W[w]

static func _bobbing(r: Dictionary, s: float) -> Dictionary:
	if r.get("bob", 0.0) == s: return r
	r = r.duplicate()
	r.bob = s
	return r

## The string and the arrow on it, between his hands.
func _show_string(near: bool) -> void:
	if not near or not f.is_visible_in_tree():
		if _string: _string.visible = false
		return
	if _string == null:
		_string = Node3D.new()
		_string.top_level = true
		for i in 2:
			var c := CylinderMesh.new()
			c.top_radius = 0.0045
			c.bottom_radius = 0.0045
			c.height = 1.0
			c.radial_segments = 4
			c.rings = 1
			var s := MeshInstance3D.new()
			s.mesh = c
			var g := StandardMaterial3D.new()
			g.albedo_color = Color("d9cfb4")
			s.material_override = g
			_string.add_child(s)
		var arrow := Fig.thing("arrow")
		if arrow: _string.add_child(arrow)
		f.add_child(_string)
	_string.visible = true
	_string.global_transform = Transform3D.IDENTITY
	var G: Transform3D = f.place("L").global_transform
	var top := G * Vector3(-0.145, 0.68, 0)
	var low := G * Vector3(-0.145, -0.68, 0)
	var mid: Vector3 = f.place("R").global_position if _pull > 0.04 else (top + low) * 0.5
	for e: Array in [[0, top, mid], [1, mid, low]]:
		var d: Vector3 = e[2] - e[1]
		_string.get_child(e[0]).transform = Transform3D(Basis(Quaternion(Vector3.UP, d.normalized())) * Basis.from_scale(Vector3(1, d.length(), 1)), (e[1] + e[2]) * 0.5)
	if _string.get_child_count() > 2:
		var s: Node3D = _string.get_child(2)
		s.visible = _pull > 0.04
		if s.visible:
			var d := (G.origin - mid).normalized()
			s.transform = Transform3D(Basis(Quaternion(Vector3.UP, d)), mid + d * 0.40)

## He has fallen: nothing is drawn any more.
func rest() -> void:
	if _string: _string.visible = false

# ---------------------------------------------------------------- the village's people

var _seed := 0.0
var _ways: Array = []
var _way := 0
var _leg_on := 0                 ## the leg his weight is on
var _shift := 6.0
var _glance_t := 0.0
var _glance := Vector2.ZERO
var _work := 0.0
var _was := 0.0
var _load := ""
var _bag: Node3D
var _staff: MeshInstance3D
var _foot := 0.0                 ## how far down in his hand it is held
var _hay: Node3D                 ## the armful he lifts, at the haystack and the trough
var _known := false
var doing: Doings.At             ## what he is at, of src/doings_of.gd
var _way_on: Array = []          ## and between two poses the things of it that are on their way: [thing, from, to]

## One of them, this frame. q: whoever has fig, x, y, z, yaw and role; o:
##   v: how fast he goes; work: one of Ways.DO or of DoingsOf.ALL (then also `with` and `up`: src/doings.gd); hammer; sit, with rate; talk: "says" or "hears"; who: a place he looks at, or null; load: "basket", "firewood", "bucket" when he goes,
##   asks: called with this Man just before he is moved, to have the last word (rite.gd); held: he carries it though he stands; clip: a movement of his own ("eat", "bless", "tend"), with rate; floor: the ground's height at (x, z); hit: called as his stroke lands; far
static func worker(q: Variant, dt: float, _h: Hero, o: Dictionary) -> void:
	var m := of(q.fig)
	if m is TrollFolk: return (m as TrollFolk).lives(q, dt, o)
	if not m._known: m._meet(q)
	m.ask()
	m.p = Vector3(q.x, q.y, q.z)
	m.yaw = q.yaw
	var v: float = o.get("v", 0.0)
	m.go = v
	m.floor_at = o.get("floor", Callable())
	m.far = o.get("far", false)
	var sits: bool = true if o.get("sit") else false
	var work: String = o.get("work") if o.get("work") else ""
	var talk: String = o.get("talk") if o.get("talk") else ""
	m._take(o.get("load") if (v > 0.1 or o.get("held") or o.get("load") == "torch") and o.get("load") else "")      # (a torch he holds though he stands: the watch stood with a flame in the air beside them)
	if m._staff: m._staff.visible = not sits and m._load != "torch" and (work == "" or q.get("role") != "elder")      # he leans it by while he works; and the hand that has the torch has no spear
	if m._hay and work != "fork": m._hay.visible = false
	# now and then he looks at something else
	m._glance_t -= dt
	if m._glance_t < 0.0:
		m._glance_t = 2.5 + randf() * 5.0
		m._glance = Vector2((randf() - 0.5) * (0.3 if randf() < 0.4 else 1.7), (randf() - 0.6) * 1.2)
	var who: Variant = o.get("who")
	if who != null: m.look = who
	elif not work and not sits:
		var a: float = m.yaw + m._glance.x * (0.5 if v > 0.1 else 1.0)
		m.look = m.p + Vector3(sin(a) * 7.0, 1.5 * m.f.size + m._glance.y, cos(a) * 7.0)
	var t := m.life + m._seed
	var does := work != "" and Doings.has(work) and (v < 0.12 or Doings.row(work).has("goes"))
	if m.doing and not does: Doings.end(m)
	if does: Doings.play(m, work, dt, v, o)
	elif sits:
		m.clip = o.get("clip", "sit")
		m.rate = o.get("rate", 1.0)
		m.rigid = true
		if who == null:
			var a := sin(t * 0.13) * 1.4 if sin(t * 0.21) > 0.2 else 0.0
			m.look = m.p + Vector3(sin(m.yaw + a) * 3.0, 1.1 if a else 0.6, cos(m.yaw + a) * 3.0)
	elif work and Ways.DO.has(work) and v < 0.12: m._works(work, dt, t, who == null, o.get("hit", Callable()))
	elif o.get("hammer"):
		m.clip = "hammer"
		m.look = null
	elif o.get("clip") and v < 0.12:
		m.clip = o.clip
		m.rate = o.get("rate", 1.0)
	elif v < 0.12: m._stands(dt, t, talk)
	else: m.bow = 0.10 if q.get("role") == "elder" else -0.05 if m._load and m._load != "bucket" else 0.02
	m._holds(v, sits)
	if o.has("asks"): o.asks.call(m)
	m.tick(dt)

func _meet(q: Variant) -> void:
	_known = true
	_seed = randf() * 100.0
	var role: String = q.get("role") if q.get("role") else ""
	_ways = ["easy"] if f.S.name == "arnor" else Ways.HANDS.get(role, ["easy", "thumb", "belt"])
	if f.parts.has("armsF"): _ways = _ways.map(func(w: String) -> String: return w + "F" if Ways.STANDS.has(w + "F") else w)      # as a woman is made
	_way = randi() % 9
	_leg_on = randi() % 2
	if role == "elder":
		_staff = MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.020
		c.bottom_radius = 0.015
		c.height = 1.52
		c.radial_segments = 7
		var a := c.get_mesh_arrays()      # its colour in its corners, for the game's own light: Godot's plain material was black by day
		var dye := PackedByteArray()
		for i in a[Mesh.ARRAY_VERTEX].size(): dye.append_array([138, 109, 78, 0])
		a[Mesh.ARRAY_CUSTOM0] = dye
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
		_staff.mesh = m
		_staff.material_override = Main.it.things.mats.held
		_foot = -0.36
		_staff.position.y = _foot
		f.place("R").add_child(_staff)
	if role in ["guard", "gateman"]:       # his spear, its foot on the ground
		_staff = Fig.thing("raidSpear")
		_foot = -0.13
		_staff.position.y = _foot
		f.place("R").add_child(_staff)

func _works(work: String, dt: float, t: float, looks: bool, lands: Callable) -> void:
	var W: Array = Ways.does(work)
	var secs: float = W[0]
	var rest: float = W[2]
	_work = fposmod(_work + dt / (0.92 + fposmod(_seed, 1.0) * 0.2), secs)
	var one: float = (secs - rest) / W[3]
	var u := fposmod(_work, one) / one if _work < secs - rest else 1.0
	track(W[1], u, 22.0, 26.0, 7.0, 0.0)
	if rest > 0.0 and u < 1.0 and _was < 0.36 and u >= 0.36 and lands.is_valid(): lands.call()
	_was = u
	if looks:
		var a := 0.55 + 0.1 * sin(t * 0.7)
		look = p + Vector3(sin(yaw) * a, 1.25 if work in ["weave", "hang", "haul"] else 0.75, cos(yaw) * a)
	puff = 1.8 if work in ["split", "fork", "haul"] else 1.1
	if work == "fork": _armful(u)

## Between his two palms from where he has scooped it up until he lets it go.
func _armful(u: float) -> void:
	if _hay == null:
		_hay = Fig.thing("grassSheaf")
		if _hay == null: return
		f.add_child(_hay)
	var k := smoothstep(0.14, 0.24, u) * (1.0 - smoothstep(0.58, 0.66, u))
	_hay.visible = k > 0.02
	_hay_k = k
	if _hay.visible: _hay_lies()

var _hay_k := 0.0
func _hay_lies() -> void:
	var a := f.place("R").position
	var b := f.place("L").position
	_hay.transform = Transform3D(Basis.from_euler(Vector3(0.2, 0.25, 0.0)).scaled(Vector3(1.25, 1.7, 2.0) * (0.6 + 0.4 * _hay_k)), (a + b) * 0.5 + Vector3(0, 0.10, 0.04))

## He stands about: the weight goes from one leg to the other, and he speaks with his hands, now the one and now both, and lets them fall between.
func _stands(dt: float, t: float, talk: String) -> void:
	_shift -= dt
	if _shift < 0.0:
		_shift = 5.0 + randf() * 9.0
		_leg_on = 1 - _leg_on
		if randf() < 0.45: _way += 1
	var n: String = ("easy" if _way % 2 or f.S.name == "arnor" else "thumb") if talk == "says" else "easy" if _staff else _ways[_way % _ways.size()]
	pose = Ways.STANDS[n][_leg_on]
	if talk == "says":
		var b := fposmod(t * 0.62, 1.0)
		var i := int(t * 0.62)
		var z := (i * 7919 % 13) / 13.0
		var a := 0.0 if z < 0.30 else sin(PI * minf(1.0, b * 1.25))
		var w := sin(t * 8.5) * 0.02
		if a > 0.08:
			if _staff == null:
				pose = Ways.STANDS.easy[_leg_on]
				reach_r = {"p": Vector3(-0.25 + 0.05 * z, 0.96 + 0.26 * a + w, 0.24 + 0.16 * a), "y": Ways.PALM_R.y, "x": Ways.PALM_R.x, "k": 9.0, "e": Vector3(-0.7, -0.8, -0.2)}
			if z > 0.62 or _staff: reach_l = {"p": Vector3(0.25 - 0.04 * z, 0.96 + 0.24 * a - w, 0.24 + 0.15 * a), "y": Ways.PALM_L.y, "x": Ways.PALM_L.x, "k": 9.0, "e": Vector3(0.7, -0.8, -0.2)}
		nod = 0.07 * sin(t * 5.2) * a
	elif talk: nod = 0.13 * maxf(0.0, sin(t * 7.5)) if sin(t * 0.9) > 0.72 else 0.0

## What he has in his arms, and the old man's staff.
func _holds(v: float, sits: bool) -> void:
	if _load and Doings.has_load(_load): Doings.carries(self, v)
	elif _load:
		var L: Dictionary = Ways.LOAD[_load]
		reach_r = L.R
		if L.has("L"): reach_l = L.L
		if v < 0.12: pose = null
		_bag.position.y = L.at.y + 0.016 * cos(gait * TAU * 2.0)
		if _load == "bucket": _bag.rotation.x = 0.10 * cos(gait * TAU)
	if _staff and not sits and _load != "torch":
		var s := cos((gait + 0.5) * TAU) if v > 0.1 else 0.0
		reach_r = {"p": Vector3(-0.33, 1.12, 0.30 + 0.13 * s if v > 0.1 else 0.27), "y": Vector3(0, 1, 0.10 + 0.16 * s if v > 0.1 else 0.06), "x": Vector3(0, -0.08, 1), "k": 14.0, "e": Vector3(-0.7, -0.7, -0.3)}

## Far off no hand of his is led, and the spear would point where the arm hangs: it stands upright beside him by itself.
func _plants() -> void:
	var at_hand := f.to_local(f.place("R").global_position)
	_staff.global_transform = f.global_transform * Transform3D(Basis.IDENTITY, Vector3(at_hand.x, 1.12 + _foot, at_hand.z + 0.03))

## He lies down to sleep: the basket, the torch, the old man's staff are set by, and whatever he was at is over (worker() shows the staff again when he is up).
func empties() -> void:
	_take("")
	if doing: Doings.end(self)
	if _staff: _staff.visible = false
	if _hay: _hay.visible = false

func _take(n: String) -> void:
	if _load == n: return
	if _bag:
		_bag.queue_free()
		_bag = null
	_load = n
	if Doings.has_load(n):
		_bag = Doings.loaded(self, n)
		return
	if n == "" or Data.mesh(n) == null:
		_load = ""
		return
	var L: Dictionary = Ways.LOAD[n]
	_bag = Node3D.new()
	for i: int in L.get("n", 1):
		var o := Fig.thing(n)
		if L.has("k"):
			o.scale = Vector3.ONE * L.k
			o.position = Vector3(0, i * 0.075, (i % 2 - 0.5) * 0.06)
			o.rotation.y = i * 0.12
		_bag.add_child(o)
	_bag.position = L.at
	_bag.rotation = L.get("tip", Vector3.ZERO)
	f.add_child(_bag)

## One far off: his movements alone will do (`far`), and when he comes near again he stands as he should at once.
static func way_off(m: Man) -> void:
	if m == null: return
	m._begun = false
	m._going = false
	m._v0 = 0.0
	m._apart = true
