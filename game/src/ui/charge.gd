class_name UiCharge
extends RefCounted
## Beside the bar of six: the runes that are active, a small tile each. One that has done what it does goes dark, and the dark is wiped off it like a clock's hand going round, with the seconds
## left on it; when it can again it blinks up once (Robin, 2026-12-29: "this 10 sec needs to show somewhere as a small icon fading like a clock"). One without a wait stands there still and smaller.

const TILE := 52.0
const SMALL := 40.0

static var _last := ""
static var _was := {}        ## id: how long it had to wait in the frame before
static var _pop := {}        ## id: 1 as it can again, or as it is spent, dying away

static func tick(dt: float, on: UiSlate) -> void:
	var sig := ""
	for id: String in Play.S.rune_on:
		var left := Runes.left(id)
		var was: float = _was.get(id, left)
		if left > was + 0.5: _pop[id] = 1.0
		if was > 0.0 and left <= 0.0:
			_pop[id] = 1.0
			Snd.say(Fight._either("rune_ready", "rise"), 0.35)
		_was[id] = left
		_pop[id] = maxf(0.0, _pop.get(id, 0.0) - dt * 2.6)
		sig += "%s%.2f%.2f " % [id, left, _pop[id]]
	if sig == _last: return
	_last = sig
	on.queue_redraw()

## Where the glass is free at the left of the bar of six and of what stands beside it.
static func free_from(hud: Hud) -> float:
	if Builder.on: return UiPieces.belt_at(hud.size, 0).x - UiPieces.CELL / 2.0 - Hud.STRAP.x - (118.0 if not Builder.k in Builder.six() else 12.0)
	var x := hud.belt_at(0).x - Hud.CELL / 2.0 - Hud.STRAP.x - 9.0
	for id: String in Play.S.rune_on: x -= (TILE if Runes.DEF[id].has("wait") else SMALL) + 6.0
	return x

static func paint(c: Control) -> void:
	if Builder.on: return
	var hud: Hud = Main.it.hud
	var at := hud.belt_at(0) - Vector2(Hud.CELL / 2.0 + Hud.STRAP.x + 9.0, 0)
	# those with a wait stand nearest to the belt
	var l: Array = Play.S.rune_on.filter(func(id: String) -> bool: return Runes.DEF[id].has("wait")) + Play.S.rune_on.filter(func(id: String) -> bool: return not Runes.DEF[id].has("wait"))
	for id: String in l:
		var w := TILE if Runes.DEF[id].has("wait") else SMALL
		tile(c, id, at - Vector2(w / 2.0, 0), w)
		at.x -= w + 6.0

static func tile(c: Control, id: String, mid: Vector2, w: float) -> void:
	var wait: float = Runes.DEF[id].get("wait", 0.0)
	var left := Runes.left(id)
	var pop: float = _pop.get(id, 0.0)
	var k := w / UiLook.measure("pocket").x
	if left <= 0.0: k *= 1.0 + 0.16 * pop * pop
	UiLook.put(c, "pocket", mid, k)
	UiRuneFlap.stone(c, id, mid, w * 0.84, 1.0, 1.0, 1.0 if left <= 0.0 else 0.72)
	if left > 0.0:
		wipe(c, Rect2(mid - Vector2.ONE * (w / 2.0 - 4.0), Vector2.ONE * (w - 8.0)), left / wait)
		if left < 100.0: UiLook.write(c, str(ceili(left)), mid + Vector2(0, 8.0), 24, UiLook.BRIGHT, UiLook.bold, 0.5, 2.4)
	elif wait > 0.0: UiLook.put(c, "pocket_over", mid, k)
	if pop > 0.0: UiLook.put(c, "pocket_now", mid, k, 0.0, Color(1, 1, 1, pop))

## The dark over a square that is still to be wiped off, u of the whole, going round with the sun from the top.
static func wipe(c: CanvasItem, r: Rect2, u: float) -> void:
	var mid := r.get_center()
	var half := r.size.x / 2.0
	var l := PackedVector2Array([mid])
	var a0 := TAU * (1.0 - clampf(u, 0.0, 1.0))
	var at := func(a: float) -> Vector2:
		var d := Vector2(sin(a), -cos(a))
		return mid + d * half / maxf(absf(d.x), absf(d.y))
	l.append(at.call(a0))
	for i in range(1, 9):
		var corner := TAU * (i * 0.125)
		if i % 2 and corner > a0 + 0.001: l.append(at.call(corner))
	l.append(at.call(TAU - 0.0001))
	if l.size() > 2: c.draw_colored_polygon(l, Color(0.05, 0.035, 0.025, 0.70))
	c.draw_line(mid, l[1], Color(UiLook.BRIGHT, 0.75), 1.6, true)
