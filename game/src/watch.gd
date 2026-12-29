class_name Watch
extends RefCounted
## The town's watch by night: whoever has a round to go and a torch for it (`torch` in his row: town.people in tools/world/south_town.py) lights it at dusk and puts it out in the morning. He holds it up before him
## (Ways.LOAD.torch); here are its flame and its light, which goes with him (Angus, GD, 2026-12-29: "a guard or two with a torch on the round").

const DARK := 0.22                ## how much night there must be
const NEAR := 120.0               ## farther off than this nobody sees the flame

static var _lit := {}             ## each who has his torch lit: [its flame, its light]

static func burns(q: Folk.Soul) -> bool: return _lit.has(q)

static func forget() -> void:
	for q: Folk.Soul in _lit: Lights.drop(_lit[q][1])
	_lit = {}

static func tick() -> void:
	var dark: bool = Main.it.sky.now.night > DARK
	for q in Folk.list:
		if not q.more.has("torch"): continue
		var on: bool = dark and q.d < NEAR and q.fig != null and q.fig.visible
		if on and not _lit.has(q):
			var f := Flame.make(0.36)
			q.fig.add_child(f)
			f.position = Ways.LOAD.torch.at + Vector3(0, 0.40, 0)
			_lit[q] = [f, Lights.source(Vector3(q.x, q.y + 1.8, q.z), 2.0, 13.0, Lights.FIRE, 0.0)]
		elif not on and _lit.has(q):
			_lit[q][0].queue_free()
			Lights.drop(_lit[q][1])
			_lit.erase(q)
		if on: _lit[q][1].at = _lit[q][0].global_position + Vector3(0, 0.3, 0)
