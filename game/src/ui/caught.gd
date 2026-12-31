class_name Caught
extends RefCounted
## What he holds up out of the water: its name and how long it is, small and low on the glass; "The longest yet" when it is true. Drawn by hud.gd, gone by itself.

static var _t := -1.0
static var _name := ""
static var _long := ""
static var _more := ""

static func show(kind: String, cm: float, new: String, own := "") -> void:
	_t = 0.0
	_name = own if own else Fishes.title(kind)
	_long = "%d cm" % roundi(cm)
	_more = "The longest yet" if new == "longest" else "Your first" if new == "first" else ""

static func hide() -> void: _t = minf(_t, 90.0) if _t < 0.0 else 99.0

static func draw(c: Control, dt: float) -> void:
	if _t < 0.0: return
	_t += dt
	var a := smoothstep(0.35, 0.75, _t) * (1.0 - smoothstep(3.2, 4.0, _t))
	if _t > 4.0: _t = -1.0
	if a <= 0.0: return
	var y := c.size.y - 200.0 - UiVitals.lift()
	var w := UiLook.wide(_name, 30, UiLook.bold)
	var w2 := UiLook.wide(_long, 24, UiLook.medium)
	var x := (c.size.x - w - w2 - 16.0) / 2.0
	UiLook.write(c, _name, Vector2(x, y), 30, Color(UiLook.BRIGHT, a), UiLook.bold, 0.0, 2.6)
	UiLook.write(c, _long, Vector2(x + w + 16.0, y), 24, Color(UiLook.CREAM, a), UiLook.medium, 0.0, 2.4)
	if _more: UiLook.write(c, _more, Vector2((c.size.x - UiLook.wide(_more, 20, UiLook.medium)) / 2.0, y + 30.0), 20, Color(Color("f0c869"), a), UiLook.medium, 0.0, 2.2)
