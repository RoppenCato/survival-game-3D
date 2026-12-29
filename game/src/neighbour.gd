class_name Neighbour
extends Object
## Who walks about under the Third Stair (docs/state/trolls.md, "The very old one"). Called once a frame by Stair while the hero is in there. All places are the cave's own metres.
## When he comes out on the ledge somebody goes by far below, with a small light on him. He looks up, and goes on. Then, as the hero is half way along, hands come up over the edge, one before him and one behind,
## and between them a face. Whoever is quick on his feet is past before they lie there; whoever has made him take both his hands back has peace from him after that. Every number is mine.

const BED := -52.0                       ## so high he goes, on what nobody has seen: the wood on his shoulders passes level with the ledge, his face a little under it
const WAY := [Vector3(-48.5, BED, 80.0), Vector3(-48.5, BED, 16.0)]
const EDGE := -34.3                      ## where the ledge ends, on the side of the abyss
const FROM := 57.0                       ## the ledge, from its upper end to its lower
const DOWN := 13.0
const SPOT := [22.0, 46.0]               ## between these he may come up

static var he: TrollOld = null
static var _went := false                ## he has gone by, this time
static var _wait := 0.0
static var _in: Stair = null

static func tick(c: Stair, dt: float, p: Vector3) -> void:
	if _in != c:
		_in = c
		he = null
		_went = false
		_wait = 1.5
		_young(c)
	if he != null and not is_instance_valid(he): he = null
	var x := p.x - Cave.AT.x
	var z := p.z - Cave.AT.z
	var on := x < -24.0 and z > DOWN - 8.0 and z < FROM and p.y - Cave.AT.y < -24.0
	if he == null and not on: return
	_wait -= dt
	if not _went:
		if on and _wait < 0.0:
			_went = true
			_wait = 14.0
			he = TrollOld.goes(Cave.AT + WAY[0], Cave.AT + WAY[1], {"under": func(_x: float, _z: float) -> float: return Cave.AT.y + BED, "cave": true})
			he.trod = _shaken
			Stair.mem()["old"] = "seen"
		return
	if Stair.mem().get("old") == "driven": return
	if he != null and he.mode == "ledge":
		if he.drove: Stair.mem()["old"] = "driven"
		return
	if _wait > 0.0 or not on or z > 42.0 or z < DOWN + 4.0: return      # half way along
	if he != null:
		if he.st == "look": return
		Beasts.gone(he)                  # he is under the ledge now, where nobody sees him
	var at := Vector3(EDGE, 0, clampf(z - 1.5, SPOT[0], SPOT[1]))
	he = TrollOld.rises(Cave.AT + at, PI / 2.0, {"cave": true, "rail": [at.z - SPOT[1], at.z - SPOT[0]]})
	he.trod = _shaken

## The least of the tussar who can run plays in the Warm Hall by the toy ships, with his back to the copper.
const PLAYS := Vector3(5.6, 0, 37.8)
const HIDES := [Vector3(10.9, 0, 36.9), Vector3(-0.4, 0, 41.9), Vector3(8.6, 0, 38.9), Vector3(3.4, 0, 42.4)]      ## beside the great bed, behind the quern, by the copper, by the fish

static func _young(c: Stair) -> void:
	if not is_instance_valid(c.room): return
	var L := []
	for a: Vector3 in HIDES: L.append(Cave.AT + a)
	TrollChild.make(Cave.AT + PLAYS, L, {"gift": "harung", "within": c.room})

## Where he sets a foot or a hand down, everything that hangs there swings, and a little dust comes off the roof.
static func _shaken(at: Vector3) -> void:
	if _in == null or not is_instance_valid(_in): return
	for q: Dictionary in _in.hung:
		var n: Node3D = q.n
		q.v += 0.9 * (1.0 if randf() < 0.5 else -1.0) / (1.0 + n.global_position.distance_to(at) * 0.03)
	var h: Hero = Main.it.hero
	for i in 2: Dust.puff(h.p + Vector3(randf_range(-3.0, 3.0), 4.5, randf_range(-3.0, 3.0)), Vector3(0, -1.2, 0), 0.5, true)
