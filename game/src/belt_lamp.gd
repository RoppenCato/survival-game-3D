class_name BeltLamp
extends RefCounted
## The horn lantern at his belt, what ten minutes about in the dark with a light give him (the achievement "dark", feats.gd; mine): it burns by itself while both his hands are free, for the bow or a great axe.
## It gives about half a torch's light and frightens nobody: wolves, webs and fire want the torch. T lights it, T once more takes a torch instead when he has one, and the third puts that out.
## Save: Play.S.feats.lamp.

const SHINES := 0.5                              ## of a torch's light
const HANGS := Vector3(-0.150, 0.985, 0.150)     ## as he stands: at his belt, before his right hip
const STRAP := 0.05
const PULL := 60.0                               ## how it swings: gravity over its length
const DRAG := 5.0

static var _it: MeshInstance3D = null
static var _way := Vector2.ZERO                  ## how far out of the plumb line it hangs, along the world's x and z
static var _speed := Vector2.ZERO
static var _off := Vector3.INF
static var _was := Vector3.ZERO
static var _went := Vector2.ZERO

static func has() -> bool: return Feats.won("dark")

## Whether it burns and is to be seen to: never under water, nor in bed.
static func burns(h: Hero) -> bool:
	return Feats.lamp() and h == Main.it.hero and not h.torch_on and not h.swim and h.visible and not (h.fixed and h.fixed.get("lie"))

## How bright he goes: 1 with a torch (cave.gd's rock asks).
static func light(h: Hero) -> float: return 1.0 if h.torch_on else SHINES if burns(h) else 0.0

## T was pressed (main.gd). True when that was all there is to it, false when the torch has its turn.
static func pressed() -> bool:
	if not has() or Play.S.torch_on: return false
	if not Feats.lamp():
		Play.S.feats.lamp = true
		Snd.at("lantern_swing", Main.it.hero.p, 0.8)
		return true
	Play.S.feats.lamp = false
	Snd.at("lantern_swing", Main.it.hero.p, 0.5, 0.85)
	return Play.count("torch") == 0

## Its place seen from the ring at his right side, which goes with his hips (Fig.hang).
static func _from_ring(h: Hero) -> Vector3:
	if _off == Vector3.INF: _off = (h.fig.S.grips.hipR[1] as Transform3D).affine_inverse() * (h.fig.sk.get_bone_global_rest(h.fig.S.at["Hips"]).affine_inverse() * HANGS)
	return _off

## Each frame, from Hero._light: hung where his belt is, swinging as he goes. False when it does not burn.
static func tick(h: Hero, dt: float) -> bool:
	if h != Main.it.hero: return false
	var on := burns(h)
	if is_instance_valid(_it): _it.visible = on
	if not on: return false
	if not is_instance_valid(_it):
		_it = Fig.thing("hornLantern")
		_it.top_level = true
		_it.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		h.add_child(_it)
		_was = Vector3.INF
	var at := h.fig.place("hipR").global_transform * _from_ring(h)
	if _was != Vector3.INF and dt > 0.0 and at.distance_to(_was) < 2.0:
		var v := Vector2(at.x - _was.x, at.z - _was.z) / dt
		var a := ((v - _went) / dt).limit_length(18.0)
		_went = v
		for i in 2:      # half a frame at a time: it is a short pendulum
			_speed += (-a / 9.8 * PULL - _way * PULL - _speed * DRAG) * dt * 0.5
			_way = (_way + _speed * dt * 0.5).limit_length(0.7)
	_was = at
	var down := Vector3(_way.x, -1.0, _way.y).normalized()
	var turn := Basis(Quaternion(Vector3.DOWN, down)) * Basis(Vector3.UP, h.yaw)
	_it.global_transform = Transform3D(turn, at)
	h.lamp.global_position = at + down * 0.10 + Vector3(sin(h.yaw), 0.25, cos(h.yaw)) * 0.55
	return true
