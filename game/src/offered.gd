class_name Offered
## What was given at a blót lies on the stones when the storm has gone, and he may take it up again and carry it to the butcher's table (Robin, 2026-12-31: "after the ritual you should be able to
## bring it to the butcher table to butcher it"; Hallveig says it herself, "The blood was theirs. The meat is ours"). The village's altar and his own. Kept in the save (c1.lain).
##   Offered.leave(beast, altar)   the rite is over with it; altar: {x, y, z, a}
##   Offered.what(add, p)          "Take it up" by the stones
##   Offered.clear(altar)          another is to lie there, or the stones are taken away: it is set down beside them

const NEAR := 2.7
const FAR := 45.0      ## it is gone the day after the next night, and only when he is so far off: nobody sees it carried away (mine)

static var _lie := []  ## [the entry in the save, the beast]

static func _all() -> Array: return Play.S.c1.get("lain", [])      # looking adds nothing to the save

static func start() -> void:
	_lie = []
	for e: Dictionary in _all():
		if e.w != Waters.now: continue
		var b := Beasts.make(e.k, e.x, e.z, {"once": true})
		b.hp = 0
		b.st = "dead"
		_on(b, e)
		_lie.append([e, b])

static func _on(b: Foe, e: Dictionary) -> void:
	Beasts.lay(b, Vector3(e.x, e.y + 1.02, e.z), e.a + PI / 2.0)
	Fight.lay_on(b, Borne.slab(e))

## One he could not carry anyway (a bear, a troll) goes with the storm.
static func leave(b: Variant, a: Variant) -> void:
	if b == null or not is_instance_valid(b): return
	if not b.k in Fight.LOADS:
		Beasts.gone(b)
		return
	if _lie.any(func(q: Array) -> bool: return is_same(q[1], b)): return
	var e := {"k": b.k, "x": a.x, "y": a.y, "z": a.z, "a": (a.get("a", 0.0) if a is Dictionary else a.a), "w": Waters.now, "d": int(Play.S.day.n)}
	Play.S.c1.get_or_add("lain", []).append(e)
	_lie.append([e, b])

static func what(add: Callable, p: Vector3) -> void:
	if Fight.carrying() != null: return
	for q: Array in _lie:
		var d := Vector2(q[0].x - p.x, q[0].z - p.z).length()
		if d < NEAR and is_instance_valid(q[1]): add.call("Take it up", q[0].x, q[0].y + 1.5, q[0].z, d - 1.6, Fight.take_up.bind(q[1]), {"who": q[1]})

static func clear(a: Variant) -> void:
	for q: Array in _lie.duplicate():
		if Vector2(q[0].x - a.x, q[0].z - a.z).length() > 1.0: continue
		if is_instance_valid(q[1]): Beasts.set_down(q[1], a.x + sin(q[0].a) * 1.5, a.z + cos(q[0].a) * 1.5)
		_forget(q)

static func _forget(q: Array) -> void:
	_lie.erase(q)
	_all().erase(q[0])

static var _t := 0.0
static func tick(dt: float) -> void:
	if _lie.is_empty(): return
	_t -= dt
	if _t > 0.0: return
	_t = 0.3
	var p: Vector3 = Main.it.hero.p
	for q: Array in _lie.duplicate():
		if not is_instance_valid(q[1]) or q[1] in Fight.loads(): _forget(q)
		elif int(Play.S.day.n) > int(q[0].d) + 1 and Vector2(q[0].x - p.x, q[0].z - p.z).length() > FAR and not Cave.inside():
			Beasts.gone(q[1])
			_forget(q)
		elif Runes.altar(Vector3(q[0].x, 0, q[0].z), 1.0) == null and (Ch1.altar() == null or Vector2(Ch1.altar().x - q[0].x, Ch1.altar().z - q[0].z).length() > 1.0): clear(q[0])      # the stones are not there any more
