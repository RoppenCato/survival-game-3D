class_name TrollOld
extends Troll
## The very old one, whom folk under Skuggaby call the Neighbour (docs/state/trolls.md): thirty metres of him, with a wood on his shoulders. Two lives.
## Afoot (`goes`): he walks by, far down or far off, so slowly that one hears the next step long before it comes. He looks up once at whoever stands there with a light, and goes on. Nothing touches him.
## By a ledge (`rises`): two hands come up over the edge, and then the head; more of him is never seen. He strikes with his hands, and it is his hands one fights: a hand that has come down lies there a while.
## A hand that has had enough he takes back and looks at. When both have, he goes, and what was stuck in them stays. Nobody kills him. Every number is mine.
##
## Here `p`, the place every other part of the game asks a foe for, is that of the hand that lies nearest the hero; he himself stands at `base`.

const LEDGE := 15.48           ## how high over his soles the stone lies that he leans on (moves_old.py)
const PALM := 17.10            ## and his wrist, when the hand lies on it
const EDGE := 11.4             ## how far before him its edge is
const REACH := 4.2             ## from his wrist to the middle of the palm

var mode := "ledge"            ## ledge, afoot
var to := Vector3.ZERO         ## afoot: where he goes
var face := INF                ## by the ledge: which way he looks
var rail := [-1e9, 1e9]        ## how far he follows along it, to his right and to his left of where he came up, in metres
var base := Vector3.ZERO
var trod := Callable()         ## called with the place wherever he sets a foot or a hand down
var drove := false             ## he has had enough of him

var _level := 0.0              ## how high the ledge is
var _along := 0.0              ## how far he has gone to the side along it
var _lead := {"L": Vector3.ZERO, "R": Vector3.ZERO}
var _aim := Vector3.ZERO
var _side := "R"
var _sore := {"L": 0.0, "R": 0.0}
var _looked := false
var _alone := 0.0
var _broken: Array[Node3D] = []
var _bone := {}
var _lamp: Node3D              ## somebody has built a cairn on his shoulder, and hung a lantern on it
var _light: OmniLight3D
const CAIRN := Vector3(-4.8, 5.1, 2.05)      ## from the root of that arm

## He comes up over an edge. at: a place on the edge; way: the way he looks; o: rail, `under` (how high the ledge is at a place), more.
static func rises(at: Vector3, way: float, o := {}) -> TrollOld:
	var q := {"face": way, "once": true}
	q.merge(o, true)
	var u := Vector3(sin(way), 0, cos(way)) * 3.0      # what a foe is set out by is where his hand will lie
	return Beasts.make("old", at.x + u.x, at.z + u.z, q) as TrollOld

## He walks from one place to another, and is gone. o: `under`, how high the ground is there where it is not the land's own.
static func goes(from: Vector3, there: Vector3, o := {}) -> TrollOld:
	var q := {"mode": "afoot", "to": there, "once": true}
	q.merge(o, true)
	return Beasts.make("old", from.x, from.z, q) as TrollOld

func put(at_x: float, at_z: float) -> void:
	super(at_x, at_z)
	if mode == "afoot":
		base = p
		yaw = atan2(to.x - p.x, to.z - p.z)
		st = "walk"
	else:
		_level = p.y
		st = "hid"
		t = 0.6

func dress_up() -> void:
	super()
	for n: String in ["L", "R"]: _bone[n] = fig.S.at["hand" + n]
	if mode == "afoot":
		body = TrollBody.new(fig)
		body.under = ground
		body.stepped = _stepped
		body.turn_most = Vector2(1.3, 0.6)
	else:
		body = TrollBody.new(fig, true)
		body.soles.assign(body.soles.filter(func(o: TrollBody.Sole) -> bool: return o.hand))
		for o in body.soles: o.low = PALM
		body.under = _ledge
		body.stepped = _hand_down
		body.stride = 0.22
		body.let_go = {_bone.L: true, _bone.R: true}
	body.slow = K.slow
	_lamp = Main.it.things.one("lanternWall")
	add_child(_lamp)
	_lamp.top_level = true
	_lamp.scale = Vector3.ONE * 2.0
	var f := Flame.make(0.11)
	_lamp.add_child(f)
	f.position = Vector3(0, -0.33, 0.215)
	_light = OmniLight3D.new()
	_light.light_color = Color("ff9f52")
	_light.omni_range = 26.0
	_light.omni_attenuation = 1.1
	_light.light_specular = 0.2
	add_child(_light)
	_light.top_level = true

## The lantern hangs where the shoulder is. By day it is out.
func _shines() -> void:
	var at := fig.bone("claR")
	var c := at * (CAIRN * size)
	_lamp.visible = visible
	_light.visible = visible and d < 260.0
	if not visible: return
	_lamp.global_position = c
	_lamp.rotation.y = yaw
	_light.global_position = c + _u() * 1.6 + Vector3(0, 0.6, 0)
	var dark: float = 1.0 if under_rock else 1.0 - smoothstep(-0.05, 0.12, Sky3.sun_at(Main.it.sky.hour).y)
	_light.light_energy = 2.2 * dark * (0.93 + 0.07 * sin(now * 7.1))

func _ledge(x_: float, z_: float) -> float:
	var g := ground(x_, z_)
	return (g if absf(g - _level) < 1.6 else _level) - LEDGE

func calm() -> bool: return st in ["hid", "walk", "gone"]
func awake() -> bool: return alive and mode == "ledge" and not calm()

func tick(dt: float) -> void:
	now += dt
	var h: Hero = Main.it.hero
	him = h
	t -= dt
	flash -= Fight.real
	open -= dt
	if st == "gone":
		Beasts.gone(self)
		return
	if mode == "afoot": _afoot(dt, h)
	else:
		if face == INF: face = atan2(h.p.x - p.x, h.p.z - p.z)
		yaw = face
		_at_ledge(dt, h)
		if off: return
	_show(dt)
	_shines()
	if mode != "afoot": _where(h)
	d = Vector2(h.p.x - p.x, h.p.z - p.z).length()
	td = d

# ---------------------------------------------------------------- afoot

func _afoot(dt: float, h: Hero) -> void:
	var left := Vector2(to.x - p.x, to.z - p.z)
	if left.length() < 3.0:
		st = "gone"
		return
	yaw = rotate_toward(yaw, atan2(left.x, left.y), dt * K.turn)
	if st == "look":
		v = Hero.toward(v, 0.0, 0.8, dt)
		if t < 0.0: st = "walk"
	else:
		v = Hero.toward(v, K.walk, 0.6, dt)
		var by := Vector2(h.p.x - p.x, h.p.z - p.z)
		var ahead := by.dot(Vector2(sin(yaw), cos(yaw)))
		if not _looked and by.length() < 90.0 and ahead < 14.0 and ahead > -8.0:
			_looked = true
			st = "look"
			t = 11.0
			if by.dot(Vector2(cos(yaw), -sin(yaw))) < 0.0: _play("look")
			Trolls.say(k, "roar", fig.bone("head").origin, 0.9)
	p += Vector3(sin(yaw), 0, cos(yaw)) * v * dt
	p.y = ground(p.x, p.z)
	base = p

## A foot of his is set down.
func _stepped(_o: TrollBody.Sole, at: Vector3) -> void:
	if not under_rock: Trolls.thump(at + Vector3(0, 0.1, 0), 2.6)
	Trolls.say(k, "step", at, 1.2)
	if trod.is_valid(): trod.call(at)

# ---------------------------------------------------------------- by the ledge

func _u() -> Vector3: return Vector3(sin(yaw), 0, cos(yaw))
func _l() -> Vector3: return Vector3(cos(yaw), 0, -sin(yaw))      ## to his left

func _at_ledge(dt: float, h: Hero) -> void:
	var s := Vector3(hx, 0, hz) - _u() * (EDGE + 3.0) + _l() * _along      # hx, hz: where he was set out
	base = Vector3(s.x, _level - LEDGE, s.z)
	var q := Vector3(h.p.x - base.x, 0, h.p.z - base.z)
	var lx := q.dot(_l())
	var fz := q.dot(_u())
	_alone = _alone + dt if absf(lx) > 24.0 or fz > 34.0 or absf(h.p.y - _level) > 9.0 else 0.0
	match st:
		"hid", "rouse":      # rouse: as the arena sets out whoever fights there
			visible = false
			if t < 0.0:
				st = "up"
				_breaks_ground()
				_play("up")
				t = fig.span("up")
				Play.did("seen:old")
		"up":
			if ct > 1.68: body.let_go.erase(_bone.R)
			if ct > 3.64: body.let_go.erase(_bone.L)
			if t < 0.0:
				st = "roar"
				_play("roar")
				t = fig.span("roar")
				_say("roar", 1.3)
		"roar", "rest", "snatch":
			if t < 0.0: _holds()
		"hold":
			_shifts(lx, dt)
			cd -= dt
			_breath -= dt
			if _breath < 0.0:
				_breath = 9.0 + rng.randf() * 8.0
				_say("idle", 0.8)
			if _alone > 6.0: _goes(false)
			elif cd < 0.0 and not h.down and _alone == 0.0: _strikes_at(lx, h, fz > 24.0)
		"wind", "strike":
			_blow_goes(h, lx, fz)
		"down":
			if ct > 10.4: body.let_go[_bone.R] = true
			if ct > 12.1: body.let_go[_bone.L] = true
			if t < 0.0: st = "gone"
	for n: String in ["L", "R"]:      # the hand that strikes is carried to where he stands; the other comes back to its place
		var want_ := _aim if n == _side and st in ["wind", "strike"] else Vector3.ZERO
		_lead[n] = (_lead[n] as Vector3).lerp(want_, 1.0 - exp(-(5.0 if want_ else 2.0) * dt))
		body.led[_bone[n]] = _l() * _lead[n].x + _u() * _lead[n].z

func _holds() -> void:
	st = "hold"
	a = {}
	cd = lerpf(K.wait[0], K.wait[1], rng.randf()) * wk * lerpf(0.55, 1.0, hp / most)

## Along the edge after him, hand over hand.
func _shifts(lx: float, dt: float) -> void:
	if absf(lx) > 7.0: _along = clampf(_along + signf(lx) * 1.7 * dt, rail[0], rail[1])

func _strikes_at(lx: float, h: Hero, off_ := false) -> void:
	if absf(lx) > 20.0: return
	var L := []
	var sum := 0.0
	for b: Dictionary in K.atk:
		if ready_at.get(b.n, 0.0) > now or b.how == "breath" and not Fight.torch_lit() or off_ and b.how == "hand": continue
		var w: float = b.w * (0.5 if b.n == last_n else 1.0)
		L.append([b, w])
		sum += w
	if L.is_empty():      # out of his reach: he puts his face down over the edge and looks
		if off_ and ready_at.get("peer", 0.0) < now:
			ready_at.peer = now + 14.0
			_play("peer")
		return
	var q := rng.randf() * sum
	var b: Dictionary = L[-1][0]
	for e: Array in L:
		q -= e[1]
		if q <= 0.0:
			b = e[0]
			break
	_side = "L" if lx > 0.0 else "R"
	a = b
	last_n = b.n
	if b.cd: ready_at[b.n] = now + b.cd
	st = "wind"
	wt = b.wind
	t = b.wind
	did = false
	_swept = false
	stroke = {"by": b.n}
	_aim = Vector3.ZERO
	_play(b.n if b.n == "breath" else b.n + _side)
	_say("tell", 1.0)
	if b.n == "sweep": body.let_go[_bone[_side]] = true

func _blow_goes(h: Hero, lx: float, fz: float) -> void:
	if st == "wind" and t <= 0.0:
		st = "strike"
		t += a.dur
		if a.how == "hand": _say("swing", 1.4)
	var s: float = a.wind - t if st == "wind" else a.end - t
	if a.n == "slam":
		if s < a.wind - 0.16:      # the last of it he does not follow him any more
			var to_ := 9.45 * (1.0 if _side == "L" else -1.0)
			var lead_ := h.v * 0.3
			_aim = Vector3(clampf(lx + lead_.dot(_l()) - to_, -10.0, 10.0), 0, clampf(fz + lead_.dot(_u()) - 12.78 - REACH, -3.0, 3.6))
		elif s > a.up: _aim = Vector3.ZERO
		if not did and s >= a.hits:
			did = true
			_comes_down(h)
	elif a.n == "sweep":
		if s < a.wind: _aim = Vector3(0, 0, clampf(fz - 15.0, -3.0, 3.6))
		elif s > a.secs[1]: _aim = Vector3.ZERO
		if s >= a.secs[0] and s <= a.secs[1] and not _swept: _brushes(h)
		if s > a.secs[1] + 1.2: body.let_go.erase(_bone[_side])
	elif a.n == "breath":
		if s > a.hits and s < 4.2: _blows(h)
	if st == "strike" and t < 0.0:
		body.let_go.erase(_bone[_side])
		_holds()

## The nearest place of one of his hands to him, and how far off it is on the ground.
func _from_hand(n: String, at: Vector3) -> Array:
	var w := fig.bone("hand" + n).origin
	var f := fig.bone("f11" + n).origin
	var c := Geometry3D.get_closest_point_to_segment(Vector3(at.x, (w.y + f.y) * 0.5, at.z), w, f)
	return [c, Vector2(at.x - c.x, at.z - c.z).length()]

func _comes_down(h: Hero) -> void:
	var w := fig.bone("hand" + _side).origin
	var c := w.lerp(fig.bone("f11" + _side).origin, 0.6)
	c.y = ground(c.x, c.z)
	if absf(c.y - _level) > 1.6: c.y = _level
	for i in 3: Trolls.thump(c + _l() * (i - 1) * 1.5 + Vector3(0, 0.1, 0), 1.7)
	Trolls.say(k, "slam", c, 1.6)
	Snd.at("leap_slam", c, 1.6, 0.5)
	if trod.is_valid(): trod.call(c)
	var far: float = _from_hand(_side, h.p)[1]
	if absf(h.p.y - c.y) > 1.8: return
	p = Vector3(c.x, c.y, c.z)
	if far < a.wide + 0.25: Fight.struck(K.dmg * a.d * dm, self, a)
	elif far < a.wide + 2.2:
		if h.dash: Fight.slipped(self)
		elif h.ground and not h.down and h.fixed == null:
			h.shove = _l() * signf((h.p - c).dot(_l())) * 2.8
			h.body.knock(0.0, 0.0, 0.6)

## The edge of the hand goes along the stone and takes with it what stands there.
func _brushes(h: Hero) -> void:
	if rng.randf() < 0.5: Dust.puff(_from_hand(_side, base + _u() * 40.0)[0], _u() * 0.5, 1.6, true)
	var q := _from_hand(_side, h.p)
	if q[1] > a.wide + 0.35 or absf(q[0].y - h.p.y) > 3.0: return
	_swept = true
	if h.dash:
		Fight.slipped(self)
		return
	var on := _l() * (1.0 if _side == "R" else -1.0)      # his right hand goes to his left
	p = Vector3(h.p.x, h.p.y, h.p.z) - on
	if Fight.struck(K.dmg * a.d * dm, self, a) != "miss" and not h.down: h.shove = on * 6.5

## He breathes out, and it is dark.
func _blows(h: Hero) -> void:
	var at := fig.bone("jaw").origin + _u() * 3.0
	if not did:
		did = true
		_say("idle", 1.5)
		if Fight.torch_lit() and not h.down:
			Trolls.say("jutul", "snuff", h.p + Vector3(0, 1.4, 0))
			Bits.burst("spark", h.lamp.global_position, 18, 0.2, 1.4, _u() * 3.0)
			if Play.S.torch_on: Play.S.torch_on = false
			else: Play.S.away = true
			Play.wear()
			UI.dirty()
	if rng.randf() < 0.4: Dust.puff(at + _l() * rng.randf_range(-2.0, 2.0), _u() * 5.0, 2.2, true)
	if h.ground and not h.down and h.fixed == null and h.dash.is_empty() and (h.shove == null or h.shove.length() < 0.5): h.shove = _u() * 1.2

# ---------------------------------------------------------------- struck

func hurt(dmg: float, where: Variant, hard := 1.0, o := {}) -> String:
	if not alive or mode == "afoot" or calm() or st in ["up", "down"]: return ""
	by_him = o.has("him")
	var what := part if part and now - _found < 0.03 else "hand" + _side
	dmg *= part_k if part else 1.0
	part = ""
	hp = maxf(0.0, hp - dmg)
	UiNumbers.dealt(self, dmg, o)
	flash = 0.11
	var at := _struck_at if now - _found < 0.03 else p + Vector3(0, 1.0, 0)
	var u := Vector3(at.x - where.x, 0, at.z - where.z).normalized()
	Bits.burst("blood", at, int(4 + 4 * minf(2.0, hard)), 0.08, 0.8, -u * 0.6)
	Bits.burst("stone", at, 5, 0.1, 0.9, -u)
	Snd.at("troll_hit", at, 1.0, rng.randf_range(0.70, 0.80))
	if hp <= 0.0:
		drove = true
		_goes(true)
		return "hit"
	if what == "eye": _takes_back("L" if rng.randf() < 0.5 else "R", 1.3)
	elif what != "head":
		var n := what.right(1)
		_sore[n] += dmg
		if _sore[n] >= K.sore and st != "snatch": _takes_back(n)
	return "hit"

func burn(_secs: float) -> void:
	if not alive or mode == "afoot" or calm() or st in ["up", "down", "snatch"]: return
	var n: String = "L" if _from_hand("L", him.p)[1] < _from_hand("R", him.p)[1] else "R"
	_sore[n] += 50.0
	if _sore[n] >= K.sore: _takes_back(n)

func bal_up(_n: float) -> bool: return false
func stagger(_s := 1.7) -> void: pass

## That hand has had enough for now.
func _takes_back(n: String, loud := 1.0) -> void:
	_sore[n] = 0.0
	body.let_go.erase(_bone[_side])
	_side = n
	st = "snatch"
	a = {}
	_play("hurt" + n)
	t = fig.span("hurt" + n)
	_say("hurt", 1.2 * loud)

## He goes back down. had: he has had enough, and leaves what was stuck in his hand.
func _goes(had: bool) -> void:
	st = "down"
	a = {}
	body.let_go.erase(_bone[_side])
	_play("down")
	t = fig.span("down")
	_say("leaves", 1.2)
	if not had: return
	Play.did("drove:old")
	var at := Vector3(p.x, _level, p.z)
	at.y = ground(at.x, at.z)
	var i := 0
	for it: String in Trolls.GIVES.old:
		Lying.add(it, Trolls.GIVES.old[it], at + _l() * (i - 0.5) * 1.1)
		i += 1

# ---------------------------------------------------------------- how it is seen

func _say(what: String, loud := 1.0, rate := 1.0) -> void:
	Trolls.say(k, what, base + Vector3(0, LEDGE + 3.0, 0) + _u() * 8.0 if mode != "afoot" else p + Vector3(0, 18, 0), loud, rate)

func _at_rest() -> String: return "idle" if mode == "afoot" else "hold"

func _stand(_dt: float) -> void:
	position = Vector3(p.x, _drawn, p.z) if mode == "afoot" else base
	basis = Basis(Vector3.UP, yaw)
	if st == "walk" and _show_one == "" and v < 0.1: _show_one = ""

func _hand_down(_o: TrollBody.Sole, at: Vector3) -> void:
	var c := Vector3(at.x, _level + 0.1, at.z) + _u() * REACH
	Trolls.thump(c, 1.1)
	Trolls.say(k, "slam", c, 0.6)
	if trod.is_valid(): trod.call(c)

## Where the hand is that lies nearest him: that is what the rest of the game has to do with. One in the air is out of reach.
func _where(h: Hero) -> void:
	if not visible: return
	var best := INF
	for n: String in ["L", "R"]:
		var q := _from_hand(n, h.p)
		var c: Vector3 = q[0]
		var g := ground(c.x, c.z)
		if absf(g - _level) > 1.6: g = _level
		var up_: float = maxf(0.0, c.y - g - 2.2)
		if q[1] + up_ * 3.0 < best:
			best = q[1] + up_ * 3.0
			p = Vector3(c.x, g + up_, c.z)
		# his hand is in the way: one goes round it along the ledge, never over the edge
		var gap := 1.75 - (q[1] as float)
		if gap > 0.0 and up_ < 0.6 and h.dash.is_empty() and not h.down and h.fixed == null and absf(h.p.y - g) < 1.6:
			var s := signf((h.p - c).dot(_l()))
			var to_: Vector3 = h.p + _l() * (s if s != 0.0 else 1.0) * minf(gap, 0.25)
			if absf(ground(to_.x, to_.z) - h.p.y) < 0.8:
				h.p.x = to_.x
				h.p.z = to_.z

## Out on open ground the earth breaks where he comes up out of it.
func _breaks_ground() -> void:
	visible = true
	if under_rock or under is Callable: return
	for i in 34:
		var s := Fig.thing("looseStone")
		if s == null: return
		var e := i / 34.0 * TAU + rng.randf() * 0.15
		var big := rng.randf_range(1.2, 3.4) * (1.25 if i % 5 == 0 else 1.0)
		var at := base + _l() * sin(e) * (8.6 + rng.randf() * 1.6) + _u() * cos(e) * (6.2 + rng.randf() * 1.4)
		add_child(s)
		s.top_level = true
		s.global_basis = Basis.from_euler(Vector3(rng.randf() * 0.6, rng.randf() * TAU, rng.randf() * 0.6)).scaled(Vector3.ONE * big / maxf(0.05, s.mesh.get_aabb().get_longest_axis_size()))
		s.global_position = Vector3(at.x, Land.height(at.x, at.z) + big * 0.08, at.z)
		_broken.append(s)
		if i % 4 == 0: Trolls.thump(s.global_position, 1.6)
