class_name Stray
extends RefCounted
## The Stray (Robin, 2026-12-29: "Kill ten enemies with a throwing axe * Rune: Your throwing axe comes back to you after 2 seconds"): a gift of the smith's (Tasks, axe10), always with him as Bear strength is; it takes none
## of the eight places and drinks no blood. Two seconds after it left his hand the axe is in it again, from wherever it came to; it goes round nobody and strikes nobody on its way (that is the Homecoming's, RuneMoves).
## How it goes home is mine: it works itself loose a moment before, rises, and turns over as it comes.

const BACK := 2.0            ## seconds from hand to hand
const LOOSE := 0.22          ## of them it stirs where it stands
const FAST := 30.0           ## metres a second home, faster from far off
const RING := 0.7            ## how long before he has it its sound begins (axe_back: six turns, each nearer)
const MOST := 0.75           ## and no longer than this on the way

static var _out: Array = []  ## those on their way: {o: the thrown thing, it, t, at: where it was last, m: what is seen, from, way: 0..1, r}

static func start() -> void:
	for q: Dictionary in _out: if is_instance_valid(q.get("m")): q.m.queue_free()
	_out = []

static func has() -> bool: return Play.S.runes.has("axeback")

## Told of all he throws (Fight._let_fly).
static func thrown(o: Dictionary) -> void:
	if o.it == "throwAxe" and has(): _out.append({"o": o, "it": o.it, "t": 0.0, "at": o.p, "slot": int(Play.S.hand)})

static func tick(dt: float) -> void:
	for i in range(_out.size() - 1, -1, -1): if _step(_out[i], dt): _out.remove_at(i)

## Whether it is done with.
static func _step(q: Dictionary, dt: float) -> bool:
	q.t += dt
	if q.has("m"): return _comes(q, dt)
	var o: Dictionary = q.o
	var flies: bool = Fight._arrows.any(func(a: Dictionary) -> bool: return is_same(a, o))
	if flies: q.at = o.p
	var hand := _hand()
	var long := minf(MOST, (q.at as Vector3).distance_to(hand) / FAST)
	if q.t < BACK - long - LOOSE: return false
	# it is taken from where it is: out of the air, or from the ground
	var from := Transform3D(Basis.IDENTITY, q.at)
	if flies:
		if is_instance_valid(o.m):
			from = (o.m as Node3D).global_transform
			o.m.queue_free()
		Fight._arrows.erase(o)
	else:
		if o.has("gone_home"): return true      # the Homecoming was quicker
		var best: Variant = null
		var m := 4.0
		for s: Dictionary in Lying.thrown():
			var d := Vector3(s.x, s.y, s.z).distance_to(q.at)
			if s.its.has(q.it) and d < m:
				m = d
				best = s
		if best == null: return true      # he has picked it up himself
		from.origin = Vector3(best.x, best.y, best.z)
		if best.has("turn"): from.basis = Basis.from_euler(Vector3(best.turn[0], best.turn[1], best.turn[2]))
		Lying._gone(best)
	# from here on it is in the bag, whatever comes between; what is seen comes after
	var s: Dictionary = Play.S
	if q.slot >= 0 and s.slots[q.slot] == null: s.slots[q.slot] = {"it": q.it, "n": 1}
	elif Play.give(q.it, 1, true) > 0: Lying.add(q.it, 1)      # no room for it: at his feet
	q.m = Fight._thing(Fight.item(q.it).get("model", q.it))
	Main.it.add_child(q.m)
	q.m.global_transform = from
	q.from = from
	q.t = 0.0
	q.long = maxf(0.12, long)
	Bits.burst("dust", from.origin, 4)
	return false

static func _hand() -> Vector3:
	var h: Hero = Main.it.hero
	var g: Node3D = h.fig.grip.get("R")
	return g.global_position if g else h.p + Vector3(0, 1.2, 0)

static func _comes(q: Dictionary, _dt: float) -> bool:
	if not is_instance_valid(q.m): return true
	var from: Transform3D = q.from
	if not q.has("heard") and LOOSE + float(q.long) - q.t <= RING:
		q.heard = true
		Snd.say(Fight._either("axe_back", "throw_axe"), 0.8)
	if q.t < LOOSE:      # it shivers and turns loose, a hand's breadth up
		var u: float = q.t / LOOSE
		q.m.global_transform = Transform3D(Basis(Vector3.UP, 0.16 * sin(q.t * 70.0) * u) * from.basis, from.origin + Vector3(0, 0.22 * u * u, 0))
		return false
	var k: float = (q.t - LOOSE) / q.long
	var to := _hand()
	var a := from.origin + Vector3(0, 0.22, 0)
	if k >= 1.0:
		q.m.queue_free()
		Snd.say(Fight._either("axe_catch", "take"), 0.8)
		Play.wear()
		Fight.ask(UI, "dirty")
		return true
	var e := k * k * (1.6 - 0.6 * k)      # slowly off, quick into the hand
	var way := (to - a)
	var at := a + way * e + Vector3(0, sin(PI * e) * minf(1.3, way.length() * 0.10), 0)
	q.m.global_transform = Fight._tumbling(at, way if way.length() > 0.1 else Vector3.FORWARD, k * q.long * -24.0)
	return false
