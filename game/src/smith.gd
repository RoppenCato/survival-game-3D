class_name Smith
extends Node3D
## Arnor, the one Ormr left alive (Robin, 2026-10-16): at the hammer by the gap in his wall (his_wall.gd) and then by his bench, on the log by the fire of an evening, standing on the shingle by the
## boat, and in the end at the hero's own home. `Play.place_arnor` says where; here is how he stands there. He turns to whoever comes near, hears him
## out with his arms loose, and moves his hands while he speaks.

const NEAR := 5.5        ## metres at which he leaves his work for the one who comes

var x := 0.0
var y := 0.0
var z := 0.0
var yaw := 1.5
var home := 1.5          ## the way he faces when nobody is near
var at := ""             ## "wall", "bench", "fire", "boat", "home", "forge"
var d := 99.0            ## how far the hero is
var fig: Fig
var _solid := []
var _greeted := false
var _nod := 0.0          ## seconds left of a greeting
var sits := false        ## at the hero's home, on a bench or by the fire

func start() -> void:
	name = "Arnor"
	fig = Fig.person({"file": "arnor", "wear": ["body", "hammer"]})
	add_child(fig)
	go("bench")

## Where he is from now on; without a place given, at the bench outside his house.
func go(where: String, p: Variant = null) -> void:
	if at == where and p == null: return
	at = where
	if p == null: p = {"x": -5.98, "z": 24.35, "yaw": 1.5}
	x = p.x
	z = p.z
	home = p.get("yaw", 0.0)
	y = p.get("y", Land.height(x, z))
	yaw = home
	position = Vector3(x, y, z)
	rotation.y = yaw
	sits = false
	at_his_post()
	_greeted = false

## At the hero's own home he goes about (src/hird_home.gd), and whoever walks into him meets him where he is.
func leaves_his_post() -> void:
	if _solid: Things.drop_solid(_solid)
	for i in range(Things.movers.size() - 1, -1, -1): if is_same(Things.movers[i], _solid): Things.movers.remove_at(i)
	_solid = [x, z, 0.32, y + 1.9, y - 1.0, "arnor", 0]
	Things.movers.append(_solid)

func stands_where_he_is() -> void:
	_solid[0] = x
	_solid[1] = z
	_solid[3] = y + 1.9
	_solid[4] = y - 1.0
	home = yaw

## He stands still where he is.
func at_his_post() -> void:
	if _solid:
		Things.drop_solid(_solid)
		for i in range(Things.movers.size() - 1, -1, -1): if is_same(Things.movers[i], _solid): Things.movers.remove_at(i)
	_solid = [x, z, 0.35, y + 1.9, y - 1.0, "arnor", 0]
	Things.solid(_solid)

func tick(dt: float) -> void:
	var h = Main.it.hero
	d = Vector2(h.p.x - x, h.p.z - z).length()
	visible = d < 170.0
	if d > 90.0: return
	if HirdHome.has_arnor():
		position = Vector3(x, y, z)
		rotation.y = yaw
		fig.parts.hammer.visible = false
		return HirdHome.shown(HirdHome.ARNOR, dt)
	sits = at == "fire"
	var near := d < NEAR and not HisWall.closing()
	var to := atan2(h.p.x - x, h.p.z - z) if near and not sits else home
	yaw = lerp_angle(yaw, to, 1.0 - exp(-5.0 * dt))
	rotation.y = yaw
	fig.parts.hammer.visible = not sits
	_stand(dt, near)

## His supper.
func _bowl(on: bool) -> void:
	if fig.held.has("L") != on: Supper.bowl(fig, on)

## His feet, his hands and his eyes are src/man.gd's; what he is at is said here.
func _stand(dt: float, near: bool) -> void:
	if Supper.on(): near = false      # he eats, and does not mind him
	_bowl(sits and Play.S.q == "sleep" and not near)
	var h: Hero = Main.it.hero
	var speaks: bool = Play.talk != null and Play.talk.who == "Arnor"
	var o := {"far": d > Man.NEAR, "sit": sits}
	if near or speaks: o.who = h.p + Vector3(0, 1.55, 0)
	_nod -= dt
	if near and not _greeted:
		_greeted = true
		_nod = fig.span("greet")
	elif d > 16.0: _greeted = false
	if sits:
		o.clip = "sit_eat" if Play.S.q == "sleep" and not near else "sit"
		o.rate = 0.35 if not near else 0.6
	elif speaks: o.talk = "says"
	elif near and _nod > 0.0: o.clip = "greet"
	elif near: o.talk = "hears"
	elif at in ["bench", "forge", "wall"]: o.hammer = true
	Man.worker(self, dt, h, o)
