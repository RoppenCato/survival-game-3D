class_name HomeTalk
extends RefCounted
## What those at his home say to one another in passing (game/text/life.json: the words are Lorne, LD's, and only those said by anybody anywhere are used here), as src/murmurs.gd has it for the villages, under the same rules
## and the same choice in the settings: one line small over the speaker's head, near by only, a good while between, never while he talks, fights or builds.

const AT := {"water": "well", "net": "nets", "lapnet": "nets", "h_net": "nets", "split": "wood", "smith": "smithy", "tool": "smithy", "pot": "pot", "meal": "supper", "supper": "supper", "fireside": "fire", "fire_whittle": "fire", "home": "fire", "h_warm": "fire",
	"h_poke": "fire", "h_tafl": "board", "h_glima": "wrestling", "h_round": "watch"}
const TWO := ["h_tafl", "h_glima"]      ## between the two who are at it; all else to whoever is near

static var who: HomeLife = null
static var _to: HomeLife = null
static var _lines: Array = []
static var _said := ""
static var _t := 0.0
static var _due := 14.0
static var _glass: UiSlate

static func forget() -> void:
	who = null
	_to = null
	_lines = []
	if _glass and is_instance_valid(_glass): _glass.visible = false

static func between(a: HomeLife, b: HomeLife) -> bool: return who != null and (who == a and _to == b or who == b and _to == a)
static func other(l: HomeLife) -> HomeLife: return _to if who == l else who if _to == l else null
static func _lasts() -> float: return 1.7 + 0.05 * _said.length()

static func tick(dt: float, lives: Array) -> void:
	if who:
		_t += dt
		if Murmurs._hush() or not lives.has(who) or not who.alive() or who.d > Murmurs.NEAR + 5.0 or who.talks():
			forget()
			_due = 9.0
			return
		if _t > _lasts() + 0.35: _next()
		if _glass:
			_glass.visible = who != null and _t < _lasts()
			if _glass.visible: _glass.queue_redraw()
		return
	_due -= dt
	if _due > 0.0: return
	_due = 1.0
	if Murmurs._hush() or Fight.hunted(): return
	var L := lives.filter(func(l: HomeLife) -> bool: return l.d < Murmurs.NEAR and l.alive() and l.st == "stay" and l.e.act != "" and not l.lies and not l.talks() and l.e.does != "doze")
	L.shuffle()
	for l: HomeLife in L:
		var k: String = AT.get(l.e.act, Sky3.season if l.e.mate else "")
		if l.e.act == "word" and l.e.mate: k = AT.get(l.e.mate.act, Sky3.season)
		if k == "" or l.e.act == "water" and l.spot.is_ != "water": continue
		var p: HomeLife = l.e.mate.who if l.e.mate else _near(l, lives) if not l.e.act in TWO else null
		if p == null and l.e.act in TWO: continue
		var s: Variant = Murmurs._draw("", k, p != null)
		if s == null: continue
		_to = p
		who = l
		_t = 0.0
		if s is Array:
			_lines = s.duplicate()
			_said = _lines.pop_front()
		else: _said = s
		if _glass == null or not is_instance_valid(_glass): _glass = UiSlate.on(Main.it.hud.world, _write)
		return

static func _near(l: HomeLife, lives: Array) -> HomeLife:
	for o: HomeLife in lives:
		if o != l and o.st == "stay" and not o.lies and not o.talks() and o.e.does != "doze" and absf(o.y - l.y) < 1.2 and o.here().distance_to(l.here()) < Murmurs.PAIR: return o
	return null

static func _next() -> void:
	if _lines.is_empty():
		forget()
		_due = randf_range(Murmurs.GAP[0], Murmurs.GAP[1])
		return
	_said = _lines.pop_front()
	_t = 0.0
	if _to:
		var a := who
		who = _to
		_to = a

static func _write(c: Control) -> void:
	if who == null or not who.alive(): return
	var a := smoothstep(0.0, 1.0, clampf(minf(_t / 0.25, (_lasts() - _t) / 0.5), 0.0, 1.0)) * (1.0 - smoothstep(Murmurs.NEAR, Murmurs.NEAR + 4.0, who.d))
	var cam: Camera3D = Main.it.cam
	var over := HomeLife._face(who) + Vector3(0, 0.42, 0)
	if (cam.global_transform.affine_inverse() * over).z > -0.4: return
	var at := cam.unproject_position(over)
	var w := UiLook.wide(_said, 22, UiLook.medium)
	if at.x < -40.0 or at.x > c.size.x + 40.0 or at.y < 0.0 or at.y > c.size.y: return
	at.x = clampf(at.x, w / 2.0 + 44.0, c.size.x - w / 2.0 - 44.0)
	at.y = maxf(at.y, 70.0)
	c.draw_texture_rect(Main.it.hud._soft, Rect2(at.x - w / 2.0 - 54.0, at.y - 36.0, w + 108.0, 58.0), false, Color(1, 1, 1, a * 0.72))
	UiLook.write(c, _said, at, 22, Color(UiLook.CREAM, a * 0.96), UiLook.medium, 0.5, 2.4)
