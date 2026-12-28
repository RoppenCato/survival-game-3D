class_name Crossbow
extends RefCounted
## The crossbow in his hand: its string, which goes with his hands as he loads it, the bolt that lies on it, and where it stands while his foot is in the stirrup.
## The shape is tools/sculpt/arms.py's: its grip at 0,0,0, its nose along y, its upper side toward UP. How he holds it is in greats.gd, what it does in fight.gd (`cocked`).

const UP := Vector3(0.342, 0.0, -0.940)
const SIDE := Vector3(0.940, 0.0, 0.342)
const TIP := Vector3(0.357, 0.345, 0.006)      ## the ends of its bow: along SIDE, along its nose, along UP
const REST := 0.300                            ## where the string lies along it when it is let go,
const NUT := 0.125                             ## and when the nut has it
const OVER := 0.027                            ## how high above the middle of the stock

## Its nose at his left foot, the upper side toward him, leaning a little away
static var STANDS := Transform3D(turned(Vector3(-0.04, -0.965, -0.26), Vector3(0, 0.26, -0.965)), Vector3(0.075, 0.03, 0.38) - Vector3(-0.04, -0.965, -0.26) * 0.50)

## How it is turned with its nose along y and its upper side toward up.
static func turned(y: Vector3, up: Vector3) -> Basis:
	y = y.normalized()
	up = (up - y * up.dot(y)).normalized()
	return Basis(up.cross(y), y, up) * Basis(SIDE, Vector3.UP, UP).transposed()

## With both hands on it the fist does not lie along the stock, for no arm turns so far with a stock at the shoulder: it stands nearly upright under it, about the stock and the long iron both.
## So the crossbow lies across his hand (`LIES`, in the fist's own measure) with its middle `UNDER` above the fist.
static var FIST := _basis(Vector3(0, 0.87, 0.50), Vector3(0.82, -0.285, 0.49))      # the fist, when it points along z with its upper side up
static var LIES := FIST.transposed() * turned(Vector3(0, 0, 1), Vector3.UP)
const UNDER := 0.034

static func _basis(y: Vector3, x: Vector3) -> Basis:
	y = y.normalized()
	x = (x - y * x.dot(y)).normalized()
	return Basis(x, y, x.cross(y))

## The right hand's part of a pose that has it at p, its nose along y and its upper side toward up.
static func fist(p: Vector3, y: Vector3, up := Vector3.UP) -> Dictionary:
	var b := turned(y, up)
	var h := b * LIES.transposed()
	p -= b * UP * UNDER
	return {"p": [p.x, p.y, p.z], "y": [h.y.x, h.y.y, h.y.z], "x": [h.x.x, h.x.y, h.x.z]}

## How far it lies so now: while he stands ready or aims, not as he goes with it in one hand; as he loads it he takes it by the stock from above, and has it so again when he takes it up.
static var _so := 0.0
static func _lies(h: Hero, u: float, dt: float) -> float:
	if u >= 0.0: _so = 1.0 - smoothstep(0.0, 0.06, u) + smoothstep(0.55, 0.61, u)
	else:
		var on: bool = h.stance is Body.Pose and h.stance.askew or h.one.get("track") != null and h.one.track.askew
		_so = lerpf(_so, 1.0 if on else 0.0, 1.0 - exp(-15.0 * dt))
	return _so

## Once a frame after he has been posed.
static func step(h: Hero, dt: float) -> void:
	var m: Node3D = h.held.get("R")
	if h.in_hand.get("R", "") != "crossbow" or not is_instance_valid(m): return
	if m.get_child_count() == 0:
		for n in ["bowstring", "bowstring", "bolt"]:
			var q := Fig.thing(n)
			if q == null: return
			m.add_child(q)
	var o := h.one
	var u: float = o.q if o.has("loads") else -1.0
	var w := smoothstep(0.05, 0.135, u) * (1.0 - smoothstep(0.62, 0.70, u))
	var so := _lies(h, u, dt)
	var has := Transform3D.IDENTITY.interpolate_with(Transform3D(LIES, LIES * UP * UNDER), so) if so > 0.001 else Transform3D.IDENTITY
	m.transform = has
	if w > 0.0:
		var B := h.body
		var there := Transform3D(Basis(B.Fq) * STANDS.basis, B.Fp + B.Fq * (STANDS.origin * B.f.size))
		m.transform = has.interpolate_with((m.get_parent() as Node3D).global_transform.affine_inverse() * there, w)
	var z := NUT if Fight.cocked >= 1.0 or u >= 0.55 else REST
	if u > 0.20 and u < 0.55:      # where his hands are
		var by := m.global_transform.affine_inverse() * ((h.body.world(h.body.right.up + 2) + h.body.world(h.body.left.up + 2)) * 0.5)
		z = clampf(minf(REST, by.y - 0.06), NUT, REST) if u > 0.26 else REST
	var mid := Vector3.UP * z + UP * OVER
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var tip := SIDE * TIP.x * s + Vector3.UP * TIP.y + UP * TIP.z
		var on := mid + SIDE * 0.010 * s
		var d := tip - on
		(m.get_child(i) as Node3D).transform = Transform3D(Basis(Quaternion(Vector3.UP, d.normalized())) * Basis.from_scale(Vector3(1, d.length(), 1)), on)
	var bolt: Node3D = m.get_child(2)
	bolt.visible = Fight.cocked >= 1.0 or u > 0.88
	bolt.position = Vector3.UP * (NUT + 0.187) + UP * 0.037
