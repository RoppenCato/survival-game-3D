class_name UiCharge
extends RefCounted
## Beside the toolbar: the stones of his moves that are awake, their signs filling red with the blood he draws. A full one steps forward in a rim of gold; when its move is made it is empty again at once.

const HIGH := 62.0
const STEP := 50.0

static var _u := {}          ## place: how full it is drawn
static var _pop := {}        ## place: 1 as it fills to the brim, dying away
static var _last := ""

static func tick(dt: float, on: UiSlate) -> void:
	var sig := ""
	for p: String in Runes.MOVES:
		var id := Runes.in_place(p)
		if id == "": continue
		var to := RuneMoves.blood(p)
		var was: float = _u.get(p, to)
		if to >= 1.0 and was < 1.0 and _pop.get(p, 0.0) <= 0.0 and was > 0.0: _pop[p] = 1.0
		_u[p] = to if to < was else move_toward(was, to, dt * 1.6)
		_pop[p] = maxf(0.0, _pop.get(p, 0.0) - dt * 2.6)
		sig += "%s%.2f%.2f " % [id, _u[p], _pop[p]]
	if sig == _last: return
	_last = sig
	on.queue_redraw()

static func paint(c: Control) -> void:
	var hud: Hud = Main.it.hud
	var l := Runes.MOVES.filter(func(p: String) -> bool: return Runes.in_place(p) != "")
	if l.is_empty() or Builder.on: return
	var at := hud.belt_at(0) - Vector2(Hud.CELL / 2.0 + 9.0 + 16.0 + STEP / 2.0 + (l.size() - 1) * STEP, 0)
	for p: String in l:
		var u: float = _u.get(p, 0.0)
		var full := u >= 1.0
		var pop: float = _pop.get(p, 0.0)
		var h := HIGH * (1.0 + 0.10 * float(full) + 0.45 * pop * pop)
		var q := at - Vector2(0, 5.0 if full else 0.0)
		if full: _rim(c, q, h)
		UiRunes.stone(c, Runes.in_place(p), q, h, u, 1.0, 1.0 if full or u > 0.0 else 0.86)
		at.x += STEP

## A brush line of gold about the stone.
static func _rim(c: Control, at: Vector2, h: float) -> void:
	var w := h * 0.36
	var l := PackedVector2Array()
	for i in 41:
		var a := i / 40.0 * TAU
		var k := pow(pow(absf(cos(a)), 3.4) + pow(absf(sin(a)), 3.4), -1.0 / 3.4)
		l.append(at + Vector2(cos(a) * k * w * (1.0 if sin(a) > 0.0 else 0.94), sin(a) * k * h * 0.485 - h * 0.012))
	c.draw_polyline(l, Color(UiLook.EDGE, 0.85), 6.0, true)
	c.draw_polyline(l, UiLook.GOLD, 2.8, true)
