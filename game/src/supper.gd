class_name Supper
## The meal with Arnor. Robin (2026-10-30): the roast is handed over and the day runs down to night. So that it is an evening and not a fault in the clock (Wayne, QA), the two of them sit
## on their logs by the fire and eat while the sun goes down over them, and the eye goes slowly round (mine). He has given the roast and the evening has begun before the first frame of it:
## whoever leaves in the middle has lost nothing.

const LONG := 10.0                              ## seconds
const SEAT := 0                                 ## the log Arnor does not sit on (Things "logSeat")
const LATE := 19.9

static var _t := -1.0
static var _from := 0.0
static var _mid := Vector3.ZERO

static func on() -> bool: return _t >= 0.0

static func start() -> void: _t = -1.0

## Under a black screen: both are seated.
static func begin() -> void:
	var h: Hero = Main.it.hero
	var log_ := Things.thing("logSeat", SEAT)
	var his := Vector3(Play.FIRE_SEAT.x, 0, Play.FIRE_SEAT.z)
	var fire := Vector3(Things.fire.x, 0, Things.fire.z)
	if log_ == null or Things.fire == null:
		if _late(Play.S.day.t): Play.S.day.t = LATE
		return
	var at := log_.at.origin
	var way := atan2(log_.at.basis.z.x, log_.at.basis.z.z)      # across the log, towards the fire
	var to := (fire - at).lerp(his - at, 0.4)
	if sin(way) * to.x + cos(way) * to.z < 0.0: way += PI
	Fig.lend("hero", "arnor", "sit_eat")
	Play.S.away = true
	Play.wear()
	h.fixed = {"x": at.x, "y": Land.height(at.x, at.z), "z": at.z, "yaw": way, "clip": "sit_eat", "rate": 0.4, "k": 200.0}
	bowl(h.fig, true)
	_mid = (at + his) / 2.0
	_mid.y = Land.height(_mid.x, _mid.z) + 0.75
	_from = Play.S.day.t
	_t = 0.0
	_eye()

static func _late(t: float) -> bool: return t < LATE and t > 4.0

static func tick(dt: float) -> void:
	if _t < 0.0: return
	_t += dt
	if _late(_from): Play.S.day.t = lerpf(_from, LATE, smoothstep(0.6, LONG - 1.2, _t))
	if _t < LONG:
		_eye()
		return
	_t = -1.0
	UI.fade(_end, 0.4)

static func _eye() -> void:
	var u := clampf(_t / LONG, 0.0, 1.0)
	Main.it.view.shows = {"at": _mid + Vector3(0, 0.35 * u, 0), "yaw": lerpf(0.15, 0.95, smoothstep(0.0, 1.0, u)), "pitch": lerpf(0.20, 0.10, u), "far": lerpf(4.3, 5.4, u), "aside": 0.0, "cut": true}

static func _end() -> void:
	var h: Hero = Main.it.hero
	bowl(h.fig, false)
	Main.it.view.shows = null
	Main.it.view.home()
	if h.fixed == null: return
	var way: float = h.fixed.yaw
	h.fixed = null
	h.p += Vector3(sin(way) * 0.75, 0, cos(way) * 0.75)
	h.p.y = Land.height(h.p.x, h.p.z)
	h.drawn = h.p.y
	Play.S.away = false
	Play.wear()
	Play.save()

## A spoon in the right fist, the bowl on the open left palm.
static func bowl(fig: Fig, on_: bool) -> void:
	fig.hold("R", "spoon" if on_ else null)
	var m := fig.hold("L", "bowl" if on_ else null)
	if m:
		m.position.z += 0.025
		m.rotate_x(PI / 2.0)
