class_name Sling
extends RefCounted
## What goes from one place on him to another in his own hand, and is seen going: the shield from his arm over his left shoulder to his back and home again,
## and the quiver out of its way, from his back to his hip. Before this they were gone from the one place and hung at the other in a single frame.
## hero.gd says where they are to be (Hero._stow); the rules only know Hero.in_hand.

const TO_BACK := 0.24              ## seconds from his arm to his back,
const TO_ARM := 0.30               ## back again when there is no hurry,
const AT_ONCE := 0.13              ## and when he guards or a foe is near
const ROUND := {"shield": Vector3(0.24, 0.16, -0.06), "quiver": Vector3(-0.14, 0.02, -0.10)}      ## how far out it goes halfway, so that it passes round him and not through

class Load:
	var n := ""                    ## the model's name
	var node: Node3D
	var u := 0.0                   ## 0 at the first of its two places, 1 at the other
	var way := 0.0                 ## which way it is going: 1, -1, or 0 when it hangs still

var f: Fig
var shield := Load.new()
var quiver := Load.new()
var pad := Vector2.ZERO            ## how much further out the shield hangs when he has a cloak under it, and how far its foot is held out from him, in radians

func _init(fig: Fig) -> void:
	f = fig

## What it is and which of its places it is wanted at. New on him, it is there at once.
func want(l: Load, n: String, there: bool, dt: float, secs: float) -> void:
	var to := 1.0 if there else 0.0
	if l.n != n:
		l.n = n
		if l.node: l.node.queue_free()
		l.node = Fig.thing(n) if n else null
		if l.node: f.add_child(l.node)
		l.u = to
	l.way = signf(to - l.u)
	l.u = move_toward(l.u, to, dt / secs)

## Set where it is now, once his bones are written.
func hang(l: Load, a: String, b: String, out: Vector3) -> void:
	if l.node == null: return
	if l.u <= 0.0: l.node.transform = f.place(a).transform
	elif l.u >= 1.0: l.node.transform = _over(b)
	else:
		var e := smoothstep(0.0, 1.0, l.u)
		var A := f.place(a).transform
		var B := _over(b)
		l.node.transform = Transform3D(Basis(A.basis.get_rotation_quaternion().slerp(B.basis.get_rotation_quaternion(), e)), A.origin.lerp(B.origin, e) + out * sin(PI * e))

func _over(b: String) -> Transform3D:
	var t := f.place(b).transform
	return t if b != "shieldBack" or pad == Vector2.ZERO else t * Transform3D(Basis(Vector3.RIGHT, pad.y), Vector3(0, pad.x, 0))

## Whether his left hand is still busy with the shield.
func busy() -> bool:
	return shield.node != null and shield.u > 0.0 and shield.u < 1.0
