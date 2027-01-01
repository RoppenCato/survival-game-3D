class_name CraftsYard
extends RefCounted
## What one sees of the craftsmen's work (src/crafts.gd): the beast that lies on the butcher's table, those that hang from the hooks beside it (or lie at the table's end, while there are none), the smoke over the smoking
## hut while there are hams in it, and his better knives on the table. Laid out anew when something has changed, never each frame.

const HOOKS := [-0.81, -0.27, 0.27, 0.81]      ## where they are along the beam (tools/sculpt, hookBeam), and how high
const HIGH := 2.20
const SMOKE := Vector3(0, 2.05, 0.80)          ## where the smoke comes out of the hut's gable
const RACK := Vector3(-0.62, 0.85, -0.12)      ## and his knives on the table
const HANGS := {"boar": "hangBoar", "deer": "hangDeer", "reindeer": "hangDeer", "wolf": "hangWolf"}
const FAR := 70.0

static var _said := ""       ## what stands there now, in a word
static var _bodies: Array = []
static var _nodes: Array = []
static var _t := 0.0

static func start() -> void:
	_said = ""
	_bodies = []
	_nodes = []
	_t = 0.0

static func look() -> void: _t = 0.0

static func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0: return
	_t = 1.0
	var t: Variant = Crafts.station("butcher") if Crafts.works("butcher") else null
	var h: Vector3 = Main.it.hero.p
	if t == null or Vector2(t.x - h.x, t.z - h.z).length() > FAR or Grounds.on(): return _shows("", null)
	var L := Crafts.beasts()
	var beam: Variant = Crafts._built("butcher", "hookB")
	var hut: Variant = Crafts._built("butcher", "smokeH")
	var smokes: bool = hut != null and Crafts.orders("butcher").any(func(w: Dictionary) -> bool: return w.it in ["smokedHam", "sausage"])
	_shows("%s|%s|%s|%s|%s" % [[t.x, t.y, t.z, t.a], L.map(func(w: Dictionary) -> String: return w.beast), [beam.x, beam.z, beam.a] if beam else "", [hut.x, hut.z] if smokes else "", Crafts.times()], {"t": t, "L": L, "beam": beam, "hut": hut if smokes else null})

static func _clear() -> void:
	for b: Variant in _bodies: if is_instance_valid(b): Beasts.gone(b)
	for n: Variant in _nodes: if is_instance_valid(n): n.queue_free()
	_bodies = []
	_nodes = []

static func _shows(said: String, o: Variant) -> void:
	if said == _said: return
	_said = said
	_clear()
	if o == null: return
	var t: Dictionary = o.t
	var L: Array = o.L
	for i in L.size():
		var kind: String = L[i].beast
		if i > 0 and o.beam and HANGS.has(kind):
			var X := Transform3D(Basis(Vector3.UP, o.beam.a), Vector3(o.beam.x, o.beam.y, o.beam.z))
			var m := _one(HANGS[kind])
			if m:
				m.transform = X * Transform3D(Basis(Vector3.UP, 0.12 * sin(i * 2.3)), Vector3(HOOKS[(i - 1) % 4], HIGH, 0))
				continue
		var b := Beasts.make("deer" if kind == "reindeer" else kind, t.x, t.z, {"once": true})
		b.hp = 0
		b.st = "dead"
		_bodies.append(b)
		if i == 0:
			Beasts.lay(b, Vector3(t.x, t.y + 1.02, t.z), t.a + PI / 2.0)
			Fight.lay_on(b, Borne.board(t))
		else:      # no hooks yet: on the ground at the table's end
			var at := Vector3(t.x, 0, t.z) + Vector3(cos(t.a), 0, -sin(t.a)) * 1.75
			Beasts.lay(b, Vector3(at.x, Land.height(at.x, at.z), at.z), t.a)
			Borne.on_table(b, Borne.board(t))
			Beasts.set_down(b, at.x, at.z)
			b.held = true
	if o.hut:
		var m := Flame.smoke(0.55)
		m.position = Transform3D(Basis(Vector3.UP, o.hut.a), Vector3(o.hut.x, o.hut.y, o.hut.z)) * SMOKE
		_add(m)
	if Crafts.times() > 2.0:
		var r := _one("knifeRackIron" if Crafts.times() > 2.9 else "knifeRack")
		if r: r.transform = Transform3D(Basis(Vector3.UP, t.a), Vector3(t.x, t.y, t.z)) * Transform3D(Basis(Vector3.UP, 0.2), RACK)

static func _one(n: String) -> Node3D:
	if Data.mesh(n) == null: return null
	var m := Main.it.things.one(n)
	_add(m)
	return m

static func _add(m: Node3D) -> void:
	Main.it.add_child(m)
	_nodes.append(m)
