class_name Kin
extends RefCounted
## What tells one beast from another of its kind (Robin, 2026-12-29: "All the animals are very easy to kill and deal very little damage. You need to balance it."): how the boars of the south, the wolves and
## the reindeer of the north are beside those of home water, so that better arms do not make their beasts harmless; which deer has antlers and turns at bay with them; where on its body an arrow or a thrown
## blade finds it. All numbers are mine; docs/state/combat.md has them weighed, tests/beast_test.gd weighs them.

## By the water, what differs from Beasts.KIND: grown by mast in the oak woods, by hunger in the snow; and the wolves under the home mountain, lean from the dark, who meet him while he has a wooden sword and a ragged shirt.
const OWN := {
	"south": {"boar": {"hp": 170.0, "dmg": 92.0, "big": 1.14}, "deer": {"hp": 56.0, "dmg": 28.0, "big": 1.04}},
	"cave": {"wolf": {"hp": 62.0, "dmg": 18.0, "big": 0.96}},
	"start": {"boar": {"hp": 84.0, "dmg": 28.0, "big": 0.96}, "deer": {"dmg": 17.0}},      # on Arnor's island, where nobody has eaten a proper meal yet (the deer and the cave's wolf strike a quarter less since he has 60 health there and not 80; the boar as before, or whoever had eaten could beat it by only hammering)
	"north": {"wolf": {"hp": 118.0, "dmg": 38.0, "big": 1.12}, "deer": {"hp": 64.0, "dmg": 34.0}}}

## Whose beasts these are: the water that stands, or the one the ring is set to.
static func water() -> String: return Arena.there if Arena.here else "" if Waters.at_home() else Waters.now

## What tells it from its kind: where it lives.
static func _where(b: Foe) -> String:
	if Waters.at_home() and not Arena.here:
		if b.cave: return "cave"
		if absf(b.hx) < 200.0 and absf(b.hz) < 200.0: return "start"      # the first island lies round nought
	return water()

## Called once for each beast as it is made (Beasts.make), before its body is.
static func suit(b: Foe) -> void:
	if b.K.has("man") or b.K.has("tame") or b.keep: return      # not a raided place's dogs
	var own: Dictionary = OWN.get(_where(b), {}).get(b.k, {})
	if own:
		b.K = b.K.merged(own, true)
		b.most = b.K.hp
		b.hp = b.most
		b.size *= own.get("big", 1.0)
	if b.k == "deer" and _bull(b): b.K = b.K.merged({"bull": true}, true)

## Our deer are stags all; of the reindeer two of five are bulls (Beasts._reindeer): it hangs on where it lives, so that it is the same one when he comes back.
static func _bull(b: Foe) -> bool: return water() != "north" or absi(int(b.hx * 7.0 + b.hz)) % 5 < 2

# ---------------------------------------------------------------- where it is hit

## Of what an arrow or a thrown blade does: the head is best, then the heart; a haunch or a leg is a poor shot.
const PLACE := {"head": 2.0, "neck": 1.5, "heart": 1.75, "chest": 1.25, "back": 0.9, "haunch": 0.75, "leg": 0.55}

## How much more or less it does where it goes in. at: where; u: the way it flies.
static func placed(b: Foe, at: Vector3, u: Vector3) -> float:
	if b.fig == null or b.K.has("man") or b is Troll: return 1.0
	return PLACE[where(b, at, u)]

static func where(b: Foe, at: Vector3, u: Vector3) -> String:
	var u_ := u.normalized()
	var c := b.fig.bone("chest").origin
	var h := b.fig.bone("hips").origin
	var n := b.fig.bone("neck").origin
	var L := maxf(0.2, n.distance_to(h))      # so long is its trunk: a stag's 0.7 m, a boar's 0.6, a wolf's 0.5
	var off := func(q: Vector3) -> float: return Geometry3D.get_closest_point_to_segment(q, at - u_ * 0.15, at + u_ * 0.55).distance_to(q)      # it goes in on so far
	if at.y - b.p.y < 0.55 * (minf(c.y, h.y) - b.p.y): return "leg"
	if off.call(b.fig.bone("head").origin) < 0.24 * L: return "head"
	if off.call(n) < 0.20 * L: return "neck"
	var side := absf(u_.dot(b.fig.global_basis.z.normalized())) < 0.8
	if side and off.call(c + (n - c) * 0.35 + Vector3.DOWN * 0.08 * L) < 0.20 * L: return "heart"      # from the side, behind the shoulder
	var in_: Vector3 = at + u_ * 0.15 if side else at
	var along: float = (in_ - h).dot((n - h).normalized()) / L
	return "chest" if along > 0.42 else "back" if along > 0.16 else "haunch"

## An arrow has struck the ground or a tree at p: a deer close by it is off, one further off lifts its head and listens.
static func startled(p: Vector3) -> void:
	for b: Foe in Beasts.list:
		if b.k != "deer" or not b.alive or b.wait > 0.0 or not b.calm(): continue
		var d := b.p.distance_to(p)
		if d < 3.5: b.flee(Main.it.hero.p)
		elif d < 12.0: b.wary = maxf(b.wary, 2.5)

# ---------------------------------------------------------------- at bay

const BAY := {"near": 5.0, "tells": 0.85, "from": 3.4, "rush": 8.0, "lasts": 0.42, "again": [5.0, 11.0]}

## A stag or a bull that is wounded and has him close behind may turn: it lowers its antlers, paws the ground, rushes a few steps, and is off again. Gives what think() gives, or [] when it does not.
static func at_bay(b: Foe, dt: float, h: Variant, dx: float, dz: float) -> Array:
	if not b.K.has("bull"): return []
	b.pz -= dt
	var aw := atan2(-dx, -dz)
	match b.st:
		"flee":
			if b.hp >= b.most or b.d > BAY.near or b.pz > 0.0 or h.down: return []
			if b.d > BAY.from and b.v > b.K.run * 0.45: return []      # he is not upon it yet, and the way is open
			b.pz = b.rng.randf_range(BAY.again[0], BAY.again[1])
			if b.rng.randf() < 0.3: return []
			b.st = "bay"
			b.wt = BAY.tells
			b.t = b.wt
			b.did = false
			Snd.at("deer", b.p, 1.0, 0.72)
			Snd.at("tell_boar", b.p, 0.8, 1.25)
			return [0.0, aw, 9.0]
		"bay":
			if b.t < 0.0:
				b.st = "gores"
				b.t = BAY.lasts
			return [0.0, aw, 9.0 if b.t > 0.18 else 0.0]
		"gores":
			if not b.did and b.d < 1.9 and absf(angle_difference(b.yaw, aw)) < 0.9:
				b.did = true
				match Fight.struck(b.K.get("dmg", 22.0) * b.dm, b, {"go": 7.0}):
					"parry": b.stagger(1.6)
					"block": b.stagger(0.5)
			if b.t < 0.0 or b.did and b.st == "gores": b.flee(h.p)
			return [BAY.rush, b.yaw, 0.0]
		"rest":
			if b.t < 0.0: b.flee(h.p)
			return [0.0, b.yaw, 0.0]
	return []
