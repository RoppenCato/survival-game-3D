class_name WaysideCart
extends RefCounted
## What is drawn along the ways by those who are met there (src/wayside_way.gd; `draws` in src/wayside_of.gd): the carter's cart behind his ox, the man with the sledge and his wood. It follows by one point and trails
## by another, as a cart does: round a bend its wheels cut the corner, uphill it leans back, and the wheels turn by as much ground as they have gone over. The ox is a beast of the farms (src/beasts.gd) who is told where to go.

const YOKE := 0.60                ## so far before the middle of her the yoke lies
const LOOKS := 1.9                ## she makes for a point of the way so far before her
const SHY := 1.7                  ## metres from her nose at which she stands and waits for him to get out of the way

var w: WaysideWay
var K: Dictionary                 ## `draws`: thing, ox, wheels: [name, how far out, how large], long: from where it is drawn to where it bears on the ground, at: where the thing's own nought is, "bears" or "drawn"; rope, lamp
var ox: Foe
var body: Node3D
var wheels: Array[Node3D] = []
var ropes: Array[MeshInstance3D] = []
var glow: Lights.Source
var solid: Array = []
var hitch := Vector2.ZERO
var bears := Vector2.ZERO
var held := false                 ## he has it in hand; a sledge stands where he let it go
var way := 1.0
var creaks := 3.0

func _init(of: WaysideWay) -> void:
	w = of
	K = w.W.draws

func _u() -> Vector2: return (hitch - bears).normalized()

## It stands on the way where they are, all of it behind them.
func comes(s: float, to: float) -> void:
	way = to
	var ahead := 0.45 if K.has("ox") else 0.0
	hitch = w.place(clampf(s + way * ahead, 0.0, w.far[-1]))
	bears = w.place(clampf(s + way * (ahead - K.long), 0.0, w.far[-1]))
	if hitch.distance_to(bears) < 0.5: bears = hitch - (w.place(clampf(s + way, 0.0, w.far[-1])) - w.place(clampf(s - way, 0.0, w.far[-1]))).normalized() * K.long
	bears = hitch - _u() * K.long
	held = true
	if K.has("ox"):
		var p := hitch - _u() * YOKE
		ox = Beasts.make(K.ox, p.x, p.y, {"once": true, "den": [[p.x, p.y]], "home": 1.0})
		ox.yaw = atan2(_u().x, _u().y)
		ox.size = 1.04
	if body == null: _make()
	body.visible = true
	for q in wheels: q.visible = true
	Things.movers.append_array(solid)
	if K.has("lamp"):
		glow = Lights.source(body.global_position, 0.9, 7.5, Lights.HEARTH, 0.5)
		glow.bare = true      # else its own posts and the load throw great dark fields over the snow
	_stands(0.0, 1.0)

func gone() -> void:
	if ox and is_instance_valid(ox): Beasts.gone(ox)
	ox = null
	if glow: Lights.drop(glow)
	glow = null
	for q: Array in solid: Things.movers.erase(q)
	if body: body.visible = false
	for r in ropes: r.visible = false

func _make() -> void:
	body = Things.it.one(K.thing)
	(body as GeometryInstance3D).visibility_range_end = 190.0
	Wayside.it.add_child(body)
	if K.has("wheels"):
		for side: float in [-1.0, 1.0]:
			var q: Node3D = Things.it.one(K.wheels[0])
			q.position = Vector3(side * K.wheels[1], K.wheels[2], 0.0)
			(q as GeometryInstance3D).visibility_range_end = 190.0
			body.add_child(q)
			wheels.append(q)
	for q: Array in K.get("with", []):
		if not Things.has(q[0]): continue
		var o: Node3D = Things.it.one(q[0])
		o.position = Body.v3(q[1])
		(o as GeometryInstance3D).visibility_range_end = 90.0
		body.add_child(o)
	for q: Array in K.get("rope", []):
		var r := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = K.get("thick", 0.009)
		c.bottom_radius = c.top_radius
		c.height = 1.0
		c.radial_segments = 5
		c.rings = 1
		r.mesh = c
		var m := StandardMaterial3D.new()
		m.albedo_color = Color("9c8455")
		m.roughness = 1.0
		r.material_override = m
		r.visibility_range_end = 60.0
		r.visible = false
		Wayside.it.add_child(r)
		ropes.append(r)
	for i in int(K.get("solids", 1)): solid.append([0.0, -9999.0, K.get("r", 0.5), 0.0, 0.0, K.thing, 100100 + i])

func seen() -> bool: return body != null and body.visible and body.global_position.distance_to(Main.it.cam.global_position) < 120.0 and Main.it.cam.is_position_in_frustum(body.global_position + Vector3(0, 0.8, 0))

## Each frame, near him. s: how far along the way he is who goes with it; goes: he is on his way.
func tick(dt: float, s: float, goes: bool) -> void:
	if body == null or not body.visible: return
	var q := w.m.v.who[0]
	if ox:
		if not is_instance_valid(ox): return
		_draws(dt, s, goes)
		hitch = Vector2(ox.p.x, ox.p.z) + Vector2(sin(ox.yaw), cos(ox.yaw)) * YOKE
	elif held: hitch = Vector2(q.x, q.z)
	elif goes and Vector2(q.x, q.z).distance_to(hitch) < 0.35:      # he has it on his shoulder again
		held = true
		q.load = Acts.carries(K.get("load", ""))
	var was := bears
	var d := hitch - bears
	if d.length() > 0.05: bears = hitch - d.normalized() * K.long
	var on := (bears - was).dot(_u())
	for o in wheels: o.rotation.x += on / float(K.wheels[2])
	_stands(on, 1.0 - exp(-9.0 * dt))
	_ropes(q)
	if goes and absf(on) > 0.2 * dt and q.d < 45.0:
		creaks -= dt
		if creaks < 0.0:
			creaks = randf_range(2.6, 6.5)
			Snd.at(K.get("sound", "cart"), body.global_position, K.get("loud", 0.35), randf_range(0.92, 1.06))

## She goes along the middle of the way beside him, waits for him, and for whoever stands before her.
func _draws(dt: float, s: float, goes: bool) -> void:
	var at := Vector2(ox.p.x, ox.p.z)
	var mine := w._nearest(at)
	var gap := (s - mine) * way + 0.15
	var to := w.place(clampf(mine + way * LOOKS, 0.0, w.far[-1]))
	var u := Vector2(sin(ox.yaw), cos(ox.yaw))
	var h := Main.it.hero
	var him := Vector2(h.p.x, h.p.z) - at
	var stands: bool = him.length() < SHY + 1.1 and him.normalized().dot(u) > 0.75
	var v := 0.0 if not goes or stands or gap < -0.35 else clampf(w.W.pace + (gap - 0.1) * 0.8, 0.0, w.W.pace * 1.5)
	if to.distance_to(at) < 0.4: v = 0.0
	ox.st = "graze"      # her name is Patience
	ox.bound = false
	ox.t = 3.0
	ox.go = lerpf(ox.go, v / float(ox.K.pace[0]), 1.0 - exp(-3.0 * dt))
	if ox.go < 0.05: ox.go = 0.0
	ox.eats = ox.go == 0.0 and w.mode == "rests"
	ox.want = atan2(to.x - at.x, to.y - at.y) if v > 0.05 else atan2(_u().x, _u().y)      # standing she stays between the shafts: left to herself she turned out of them, yoke and all
	ox.hx = at.x
	ox.hz = at.y

## Where it bears on the ground, and leaning as that does.
func _stands(_on: float, k: float) -> void:
	var u := _u()
	var side := Vector2(u.y, -u.x)      # to its left
	var r: float = K.wheels[1] if K.has("wheels") else 0.24
	var a := Land.height(bears.x + side.x * r, bears.y + side.y * r)
	var b := Land.height(bears.x - side.x * r, bears.y - side.y * r)
	var fore := ox.p.y if ox else Land.height(hitch.x, hitch.y)
	var z := Vector3(u.x * K.long, fore - (a + b) * 0.5, u.y * K.long).normalized()
	var x := Vector3(side.x * r * 2.0, a - b, side.y * r * 2.0)
	var y := z.cross(x).normalized()
	x = y.cross(z).normalized()
	var o := Vector3(bears.x, (a + b) * 0.5, bears.y) if K.get("at", "bears") == "bears" else Vector3(hitch.x, fore, hitch.y)
	var was := body.global_transform
	var B := Basis(x, y, z)
	if k < 1.0:
		o.y = lerpf(was.origin.y, o.y, k)
		B = Basis(was.basis.orthonormalized().get_rotation_quaternion().slerp(B.get_rotation_quaternion(), k))
	body.global_transform = Transform3D(B, o)
	if glow: glow.at = body.global_transform * Body.v3(K.lamp)
	for i in solid.size():
		var p := bears + u * (K.get("solid_at", [0.0])[i] as float)
		solid[i][0] = p.x
		solid[i][1] = p.y
		solid[i][3] = o.y + K.get("tall", 0.6)
		solid[i][4] = o.y - 1.0

## Where the halter goes round her muzzle, on his side.
func _head() -> Vector3:
	var i := ox.fig.sk.find_bone("head")
	return ox.fig.sk.global_transform * ox.fig.sk.get_bone_global_pose(i) * Vector3.ZERO + Vector3(cos(ox.yaw), 0, -sin(ox.yaw)) * 0.08

## From its prow to his shoulder, while he has it.
func _ropes(q: Folk.Soul) -> void:
	for i in ropes.size():
		ropes[i].visible = held and q.fig.visible and q.d < 60.0
		if not ropes[i].visible: continue
		var a := _head() if ox else (body if K.rope[i].size() > 1 else q.fig).global_transform * Body.v3(K.rope[i][0])      # from the sledge to his shoulder; and over it, down to his hand
		var hand := q.fig.place("R").global_position
		var b := q.fig.global_transform * Body.v3(K.rope[i][1]) if K.rope[i].size() > 1 else hand
		if ox and (w.mode != "goes" or a.distance_to(b) > 1.4): ropes[i].visible = false      # it hangs down when he does not lead her
		var l := b - a
		if l.length() < 0.05: continue
		ropes[i].global_transform = Transform3D(Basis(Quaternion(Vector3.UP, l.normalized())) * Basis.from_scale(Vector3(1, l.length(), 1)), (a + b) * 0.5)
