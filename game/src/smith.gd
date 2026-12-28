class_name Smith
extends Node3D
## Arnor, the one Ormr left alive (Robin, 2026-10-16): at the hammer by his bench, on the log by the fire of an evening, standing on the shingle by the
## boat, and in the end at the hero's own home. `Play.place_arnor` says where; here is how he stands there. He turns to whoever comes near, hears him
## out with his arms loose, and moves his hands while he speaks.

const NEAR := 5.5        ## metres at which he leaves his work for the one who comes

var x := 0.0
var y := 0.0
var z := 0.0
var yaw := 1.5
var home := 1.5          ## the way he faces when nobody is near
var at := ""             ## "bench", "fire", "boat", "home"
var d := 99.0            ## how far the hero is
var fig: Fig
var _solid := []
var _greeted := false
var _nod := 0.0          ## seconds left of a greeting
var _other := 0.0        ## until he stands another way
var _stands := "idle"

func start() -> void:
	name = "Arnor"
	fig = Fig.person({"file": "arnor", "wear": ["body", "hammer"]})
	add_child(fig)
	go("bench")

## Where he is from now on; without a place given, at the bench outside his house.
func go(where: String, p: Variant = null) -> void:
	if at == where and p == null: return
	at = where
	if p == null: p = {"x": -2.38 - Houses.HW, "z": 24.35, "yaw": 1.5}
	x = p.x
	z = p.z
	home = p.get("yaw", 0.0)
	y = p.get("y", Land.height(x, z))
	yaw = home
	position = Vector3(x, y, z)
	rotation.y = yaw
	if _solid: Things.drop_solid(_solid)
	_solid = [x, z, 0.35, y + 1.9, y - 1.0, "arnor", 0]
	Things.solid(_solid)
	_greeted = false

func tick(dt: float) -> void:
	var h = Main.it.hero
	d = Vector2(h.p.x - x, h.p.z - z).length()
	visible = d < 170.0
	if d > 90.0: return
	var sits := at == "fire"
	var near := d < NEAR
	var to := atan2(h.p.x - x, h.p.z - z) if near and not sits else home
	yaw = lerp_angle(yaw, to, 1.0 - exp(-5.0 * dt))
	rotation.y = yaw
	fig.parts.hammer.visible = not sits
	_stand(dt, near, sits)
	fig.tick(dt)

func _stand(dt: float, near: bool, sits: bool) -> void:
	var speaks: bool = Play.talk != null and Play.talk.who == "Arnor"
	if sits:
		fig.play("eat" if Play.S.q == "sleep" and not near else "sit", 0.35 if not near else 0.6, 0.4)
		return
	_nod -= dt
	if near and not _greeted:
		_greeted = true
		_nod = fig.span("greet")
	elif d > 16.0: _greeted = false
	if speaks: fig.play("talk", 0.9, 0.3)
	elif near: fig.play("greet" if _nod > 0.0 else "listen", 1.0, 0.3)
	elif at == "bench": fig.play("hammer", 1.0, 0.25)
	else:
		_other -= dt
		if _other < 0.0:
			_other = randf_range(7.0, 15.0)
			_stands = ["idle", "idle_arms", "idle_hip"].pick_random()
		fig.play(_stands, 0.8, 0.6)
