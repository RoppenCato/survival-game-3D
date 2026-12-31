class_name UiSays
extends RefCounted
## What somebody says while one goes on with what one is at: a line over his head, one after another, gone by itself; no board, no key, nothing stops (Gamli beside him on the jetty: src/gamli.gd). If he stands outside the
## picture it is written at the edge toward him. What he thinks himself (who null) stands high in the middle, in slanting letters on a dark ground: low down it lay over his own legs and the choices of E.

static var _q: Array = []          ## [{who: Folk.Soul or null, x, big, wait}]
static var _t := 0.0
static var _last := -99.0
static var _glass: UiSlate
static var who: Folk.Soul = null      ## he over whose head a line stands just now, or null: who else has something to say waits until he is done
static var hush := Callable()         ## whether somebody else speaks just now (what people say in passing): lines that are in no hurry wait for that (quiet)

static func forget() -> void:
	_q = []
	who = null
	if _glass and is_instance_valid(_glass): _glass.visible = false

static func busy() -> bool: return not _q.is_empty()
## Seconds since anybody said anything.
static func still() -> float: return 0.0 if _q else UI.clock - _last

## Nobody says anything: a line that is in no hurry may come.
static func quiet() -> bool: return _q.is_empty() and Play.talk == null and not (hush.is_valid() and hush.call())

## Said after what is being said already; now: it cuts that short ("There! Now!").
static func say(who: Folk.Soul, lines: Array, now := false, big := false) -> void:
	if now and _q:
		_q = []
		_t = 0.0
	for x: String in lines: _q.append({"who": who, "x": x, "big": big})
	if _glass == null or not is_instance_valid(_glass): _glass = UiSlate.on(Main.it.hud.world, _write)

static func _long(s: Dictionary) -> float: return 1.5 + 0.052 * str(s.x).length()

static func tick(dt: float) -> void:
	if _q.is_empty(): return
	_last = UI.clock
	if Play.talk != null or UI.is_open() != "" or Rite.quiet(): return forget()
	var s: Dictionary = _q[0]
	if s.who != null and (not is_instance_valid(s.who.fig) or s.who.d > 16.0): return forget()
	_t += dt
	if _t > _long(s) + 0.25:
		_t = 0.0
		_q.pop_front()
	who = _q[0].who if _q else null
	_glass.visible = not _q.is_empty()
	if _q: _glass.queue_redraw()

static func _write(c: Control) -> void:
	if _q.is_empty(): return
	var s: Dictionary = _q[0]
	var a := smoothstep(0.0, 1.0, clampf(minf(_t / 0.18, (_long(s) - _t) / 0.4), 0.0, 1.0))
	if a <= 0.0: return
	var size := 30 if s.big else 25
	var f: Font = UiLook.medium if s.who != null else UiLook.italic
	var w := UiLook.wide(s.x, size, f)
	var at := Vector2(c.size.x * 0.5, c.size.y * 0.25)
	if s.who != null:
		var cam: Camera3D = Main.it.cam
		var over: Vector3 = (s.who.fig as Node3D).global_position + Vector3(0, 1.30 if s.who.sits else 2.06, 0)
		var into := cam.global_transform.affine_inverse() * over
		at = cam.unproject_position(over)
		if into.z > -0.3: at = Vector2(0.0 if into.x < 0.0 else c.size.x, c.size.y * 0.62)
		at.x = clampf(at.x, w * 0.5 + 60.0, c.size.x - w * 0.5 - 60.0)
		at.y = clampf(at.y, 90.0, c.size.y * 0.80)
	if s.who == null: Main.it.hud.ground(c, Rect2(at.x - w * 0.5 - 24.0, at.y - 29.0, w + 48.0, 43.0), a)
	else: c.draw_texture_rect(Main.it.hud._soft, Rect2(at.x - w * 0.5 - 60.0, at.y - size * 1.7, w + 120.0, size * 2.7), false, Color(1, 1, 1, a * 0.80))
	UiLook.write(c, s.x, at, size, Color(UiLook.GOLD if s.big else UiLook.CREAM, a), f, 0.5, 2.4)
