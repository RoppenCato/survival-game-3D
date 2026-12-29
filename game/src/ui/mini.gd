class_name UiMini
extends Control
## The small map in its rim of oak in the corner: the land round him, turning with him or with north up; the way to a quest at the rim; the season and the hour on two
## small discs; the wind's vane. Of quests only those he tracks (Robin, 2026-12-29: "The minimap should only show quests that are tracked"): the ground each leads to with its number, or that number at the rim.

const R := 92.0              ## of the picture
const RIM := 110.0
const ZOOMS := [0.9, 1.4, 2.2, 3.2, 4.6]      ## how many units a metre is; which of them is his own choice, kept (UI.choices.near)

var paper: UiChart.Paper
var _zoom := 3.2
var _top: UiSlate
var _up := Vector2(0, -1)
var _pressed := [0.0, 0.0]        ## the studs - and + light up for a moment when their key is pressed

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper = UiChart.Paper.new(R + 1.0)
	paper.size = Vector2(R + 1.0, R + 1.0) * 2.0
	add_child(paper)
	_top = UiSlate.on(self, _paint)
	_zoom = ZOOMS[_near()]

func _middle() -> Vector2: return Vector2(size.x - 18.0 - 125.0, 18.0 + 125.0 - 8.0)

# ---- nearer and farther: the keys + and -, the wheel with Alt held, and with the pointer free the wheel over it and the two studs on its rim ----

static func _near() -> int: return clampi(UI.choices.near, 0, ZOOMS.size() - 1)

static func set_near(n: int) -> void:
	UI.choices.near = clampi(n, 0, ZOOMS.size() - 1)
	UI.save_settings()

func zoom(by: int) -> void:
	_pressed[0 if by < 0 else 1] = 1.0
	if _near() + by != clampi(_near() + by, 0, ZOOMS.size() - 1): return
	set_near(_near() + by)
	Snd.say("tap", 0.3, 1.0 + 0.12 * by)

func _stud(i: int) -> Vector2: return _middle() + Vector2.from_angle((0.62 if i == 0 else 0.38) * PI) * (RIM - 1.0)

## Which of the studs the pointer is on: 0 is -, 1 is +, -1 none.
func _on_stud(at: Vector2) -> int:
	for i in 2: if at.distance_to(_stud(i)) < 16.0: return i
	return -1

## What of his keys and his mouse is the small map's; true if it was.
func take(e: InputEvent) -> bool:
	if not visible or not e.is_pressed(): return false
	if e is InputEventKey:
		var by := _sign_of(e)
		if by: zoom(by)
		return by != 0
	if not e is InputEventMouseButton: return false
	var over: bool = UI.pointing() and e.position.distance_to(_middle()) < RIM + 14.0
	if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and (over or e.alt_pressed and not Builder.on):
		zoom(1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
		return true
	if e.button_index == MOUSE_BUTTON_LEFT and over and _on_stud(e.position) >= 0:
		zoom(-1 if _on_stud(e.position) == 0 else 1)
		return true
	return false

## + and - as they are printed on his own keyboard, wherever they sit there (on a Swedish one they are not where an English one has them), and on the number pad.
static func _sign_of(e: InputEventKey) -> int:
	if e.ctrl_pressed or e.alt_pressed: return 0
	if e.keycode in [KEY_PLUS, KEY_EQUAL] or e.physical_keycode == KEY_KP_ADD: return 1
	if e.keycode == KEY_MINUS or e.physical_keycode == KEY_KP_SUBTRACT: return -1
	return 0

func tick(dt: float) -> void:
	var panel := UI.is_open()
	visible = panel in ["", "bag", "shop"] and Main.it.hud.visible and Main.it.view.shows == null and not Builder.board_open() and not (panel == "bag" and UI.it.panels.bag.covers)      # the board of pieces reaches over it, and many large bags on a narrow glass
	if not visible: return
	var m := _middle()
	paper.position = m - paper.size / 2.0
	for i in 2: _pressed[i] = maxf(0.0, _pressed[i] - dt * 3.0)
	var up := Vector2(0, -1)
	if UI.choices.turning:
		var f: Vector3 = -Main.it.cam.global_basis.z
		if Vector2(f.x, f.z).length() > 0.05: up = Vector2(f.x, f.z).normalized()
	_up = up
	var fast: float = 0.55 if Play.S.aboard else 1.5 if Cave.inside() else 1.0
	_zoom = lerpf(_zoom, ZOOMS[_near()] * fast, 1.0 - exp(-6.0 * dt))
	paper.aim(UiChart.here(), _zoom, up)
	_top.queue_redraw()

func _turn(d: Vector2) -> Vector2: return Vector2(d.dot(Vector2(-_up.y, _up.x)), -d.dot(_up))

# ---- the rim and what is on it ----

func _paint(c: Control) -> void:
	var m := _middle()
	var here := UiChart.here()
	UiLook.put(c, "rim_shade", m)
	var edge := []
	var under := Cave.inside()
	var out := _turn(UiChart.way_out() - here) * _zoom      # in the cave nothing of the world above but the way back to it
	if under and out.length() < R - 11.0: UiLook.put(c, "sign_cave", m + out, 0.75)
	_areas(c, m, here, under)
	for p in [] if under else UiChart.places:
		if p.pic == "" or not UiChart.seen(p.x, p.z): continue
		var s := _turn(Vector2(p.x, p.z) - here) * _zoom
		if s.length() < R - 9.0 and not (p.rank >= 3 and _zoom > 1.35): UiLook.put(c, "sign_" + p.pic, m + s, 0.62)
	for q in [] if under else UiChart.living():
		if q.has("w"): continue
		var s := _turn(Vector2(q.x, q.z) - here) * _zoom
		var off := s.length() > R - 11.0
		if off and q.has("pin"):
			edge.append([q, s.normalized()])
			continue
		if off: continue
		if q.has("pin"): UiLook.put(c, "mark_" + q.pin, m + s, 0.62)
		elif q.has("ware"): UiSigns.shop(c, q.ware, m + s, 10.0)
		else: UiLook.put(c, "sign_" + q.pic, m + s, 0.66)
	for q: Dictionary in _grounds: if q.inside and q.s.length() > 15.0: UiAreas.boss(c, m + q.s, q.n, q.ready, 0.72)
	if Runes.on("keenEye"):
		for b in Beasts.list:
			if not b.alive or b.K.has("man") and Runes.step("keenEye") < 2 or b.d > Runes.num("keenEye", "far"): continue
			var s := _turn(Vector2(b.x, b.z) - here) * _zoom
			if s.length() > R - 8.0: continue
			c.draw_circle(m + s, 4.6, Color("2a180c"), true, -1.0, true)
			c.draw_circle(m + s, 3.2, Color("c04a34") if b.K.has("foe") else Color("f3e2b4"), true, -1.0, true)
	UiSides.on_map(c, m, func(p: Vector2) -> Vector2: return _turn(p - here) * _zoom, R - 9.0)
	var way := _turn(UiChart.heading())
	UiLook.put(c, "hero", m, 0.92, atan2(way.x, -way.y))
	UiLook.put(c, "rim", m)
	var n := _turn(Vector2(0, -1)) * (RIM - 9.0)
	if under and out.length() >= R - 11.0: UiLook.put(c, "sign_cave", m + out.normalized() * (RIM - 9.0), 1.0)
	if not under: UiLook.write(c, "N", m + n + Vector2(0, 7.5), 22, UiLook.GOLD, UiLook.bold, 0.5, 2.6, Color("20130b"))
	if not under: _vane(c, m)
	_year(c, m + Vector2.from_angle(0.80 * PI) * (RIM + 5.0))
	_hour(c, m + Vector2.from_angle(0.20 * PI) * (RIM + 5.0))
	for q in edge:
		UiLook.put(c, "mark_" + q[0].pin, m + q[1] * (RIM - 10.0), 0.55)
	for q: Dictionary in _beyond(): UiSigns.beyond(c, m + q.at * (R - 13.0 if _taken(q.turn) else RIM - 9.0), q.to, q.n, q.ready, 0.62 if q.ready else 0.74)
	var over := _on_stud(UI.at) if UI.pointing() else -1
	for i in 2:
		var end: bool = _near() == (0 if i == 0 else ZOOMS.size() - 1)      # no farther, no nearer: it stands faint
		UiLook.put(c, ["stud_minus", "stud_plus"][i] + ("_over" if over == i or _pressed[i] > 0.0 else ""), _stud(i), 1.0, 0.0, Color(1, 1, 1, 0.55 if end else 1.0))

var _grounds: Array = []          ## of the quests he tracks: {n, ready, s: where from the middle, to: which way, inside: on the map, within: he stands on it}

## What lies beyond the round: of each quest its nearest ground, if none of it is in sight; two that lie the same way stand beside each other on the rim, each pointing its own way.
func _beyond() -> Array:
	var by := {}
	for q: Dictionary in _grounds:
		if q.inside or q.within: by[q.n] = null
		elif not by.has(q.n) or by[q.n] != null and q.s.length() < by[q.n].s.length(): by[q.n] = q
	var o: Array = by.values().filter(func(q: Variant) -> bool: return q != null)
	for q: Dictionary in o: q.turn = q.to.angle()
	o.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.turn < b.turn)
	for pass_ in 14:
		for i in o.size() if o.size() > 1 else 0:
			var a: Dictionary = o[i]
			var b: Dictionary = o[(i + 1) % o.size()]
			var short: float = ROOM - (b.turn - a.turn + (TAU if i == o.size() - 1 else 0.0))
			if short <= 0.0: continue
			a.turn -= short / 2.0
			b.turn += short / 2.0
	for q: Dictionary in o: q.at = Vector2.from_angle(q.turn)
	return o

## Whether the year's disc, the hour's or a stud stands on the rim that way: a mark is then drawn a little further in, and points as truly.
func _taken(a: float) -> bool:
	for q: Array in [[0.80, 0.34], [0.20, 0.34], [0.62, 0.20], [0.38, 0.20]]: if absf(angle_difference(q[0] * PI, a)) < q[1]: return true
	return false

const ROOM := 0.27               ## so far from each other at least, in radians

## The ground of what he tracks, as far as the round shows it.
func _areas(c: Control, m: Vector2, here: Vector2, under: bool) -> void:
	_grounds = []
	for q: Dictionary in UiAreas.tracked():
		for a: Dictionary in q.areas:
			var at := Vector2(a.x, a.z)
			if under and at.distance_to(here) > 400.0: continue
			var s := _turn(at - here) * _zoom
			var b := a.duplicate()
			b.r = maxf(a.r, 12.0 / _zoom)
			_grounds.append({"n": q.n, "ready": q.ready, "s": s, "to": s.normalized(), "inside": s.length() < R - 14.0, "within": s.length() < b.r * _zoom})
			if s.length() > R + b.r * _zoom: continue
			var line := PackedVector2Array()
			for p in UiAreas.outline(b, q.id): line.append(m + _turn(p - here) * _zoom)
			if _round.is_empty() or _round_at != m:
				_round_at = m
				_round = PackedVector2Array()
				for i in 64: _round.append(m + Vector2.from_angle(TAU * i / 64.0) * (R - 3.0))
			UiAreas.wash(c, line, a.known, false, 0.8, _round, 0.45 if _grounds[-1].within else 1.0)

var _round := PackedVector2Array()
var _round_at := Vector2.ZERO

func _vane(c: Control, m: Vector2) -> void:
	var w := _turn(_wind())
	if w.length() < 0.01: return
	UiLook.put(c, "vane", m - w.normalized() * (RIM + 7.0), 1.0, w.angle())

## Where the wind blows to.
func _wind() -> Vector2:
	var w = Sky3.now.get("blow")
	return w if w is Vector2 else Vector2.ZERO

func _year(c: Control, at: Vector2) -> void:
	var s := Waters.season(Play.S.get("season", "summer"))
	UiLook.put(c, "year", at)
	UiLook.put(c, "year_" + s, at)
	var i := maxi(0, ["spring", "summer", "autumn", "winter"].find(s))
	UiLook.put(c, "year_hand", at, 1.0, PI / 2.0 + i * PI / 2.0)

## The sky of the hour in a ring: the sun goes over from sunrise to sunset, then the moon.
func _hour(c: Control, at: Vector2) -> void:
	var t: float = Play.S.day.t
	var night := smoothstep(20.2, 21.6, t) if t > 12.0 else 1.0 - smoothstep(4.2, 5.6, t)
	var low := maxf(1.0 - absf(t - 5.4) / 1.5, 1.0 - absf(t - 20.3) / 1.6)
	var sky := Color("86c0dc").lerp(Color("1f2b4a"), night).lerp(Color("eaa765"), clampf(low, 0.0, 1.0) * 0.8)
	c.draw_circle(at, 19.0, sky, true, -1.0, true)
	if night > 0.6:
		for q in [Vector2(-9, -8), Vector2(5, -12), Vector2(11, -4), Vector2(-3, -5)]: c.draw_circle(at + q, 0.9, Color(1, 1, 0.92, (night - 0.6) * 2.0))
	for q in [["hour_sun", 4.8, 20.9], ["hour_moon", 20.6, 29.0]]:
		var u := t if t >= q[1] or q[1] < 12.0 else t + 24.0
		var f: float = (u - q[1]) / (q[2] - q[1])
		if f > 0.0 and f < 1.0: UiLook.put(c, q[0], at + Vector2(-cos(f * PI) * 14.0, 8.0 - sin(f * PI) * 18.0), 0.9)
	UiLook.put(c, "hour", at)

static func _broken(words: String, w: float, big: int, f: Font = UiLook.bold_italic) -> Array:
	var o := []
	var l := ""
	for q in words.split(" "):
		if l and UiLook.wide(l + " " + q, big, f) > w:
			o.append(l)
			l = q
		else: l = q if l == "" else l + " " + q
	if l: o.append(l)
	return o
