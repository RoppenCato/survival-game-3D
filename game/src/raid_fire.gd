class_name RaidFire
extends RefCounted
## Thatch that burns (docs/raid-3d.md, "Ways in"): a lit torch thrown on a roof of straw. It creeps from piece to piece, falls in and leaves the rafters black; the place's own leave what they do and put it
## out if they can; what stands inside is lost to him as to them. In rain it dies. Turf does not burn, nor boards.

const REACH := 9.0                ## so far he throws a torch
const CATCH := 4.0                ## seconds until a piece burns well
const LASTS := 34.0               ## and until it falls in
const SPREADS := [3.0, 6.5]       ## from one piece to the next
const LEAPS := 6.5                ## metres to another house, by night wind and sparks; never in rain
const MOST := 26                  ## flames seen at once
const DOUSE := 8.0                ## seconds one pair of hands takes to a piece

## A house with a thatch: {room, box (as the house lies, before it is turned: Houses.into), at, pieces: [{g, p, t: how long it has burned or -1, next, gone, fl: its flame}], on, t, light, smoke, told}
static var roofs: Array = []
static var _torch := {}           ## the one in the air: {node, a, b, t, roof}
static var _acc := 0.0

static func start() -> void:
	for r: Dictionary in roofs: _out(r)
	roofs = []
	_clean_map()
	if _torch.get("node") != null and is_instance_valid(_torch.node): _torch.node.queue_free()
	_torch = {}

## The thatched houses within r metres of a place, once it stands.
static func learn(at: Vector2, r: float) -> void:
	var by := {}
	for q: Dictionary in Houses.rooms:
		if Vector2((q.x0 + q.x1) / 2.0, (q.z0 + q.z1) / 2.0).distance_to(at) > r: continue
		by[q] = {"room": q, "box": Rect2(q.x0, q.z0, q.x1 - q.x0, q.z1 - q.z0).grow(1.3), "pieces": [], "on": false, "t": 0.0, "light": null, "smoke": null, "told": false}
	for g in Things.raw.size() / 16:
		if Things.off[g]: continue
		var n: String = Things._list[Things.kind_of[g]].name
		if not (n.begins_with("bRoof_") or n.begins_with("bRidge_")): continue
		var a := g * 16
		var p := Vector3(Things.raw[a + 9], Things.raw[a + 10], Things.raw[a + 11])
		for q: Dictionary in by:
			if not by[q].box.has_point(Houses.into(q, p.x, p.z)): continue
			by[q].pieces.append({"g": g, "p": p, "t": -1.0, "next": 0.0, "gone": false, "fl": null, "ridge": n.begins_with("bRidge")})
			break
	_of_one_shape(by, at, r)
	for q: Dictionary in by:
		var r_: Dictionary = by[q]
		if r_.pieces.filter(func(k: Dictionary) -> bool: return not k.ridge).size() < 3: continue      # turf, or no roof of its own
		var s := Vector3.ZERO
		for k: Dictionary in r_.pieces: s += k.p
		r_.at = s / r_.pieces.size()
		roofs.append(r_)

## A village's own house is one shape (tools/world/homes.py), and its list says where the middle of each piece of its thatch is ("straw"). All of it burns as one roof, whatever rooms are under it.
static func _of_one_shape(by: Dictionary, at: Vector2, r: float) -> void:
	for n: String in Things.kinds:
		var straw: Array = Data.shapes().get(n, {}).get("straw", [])
		if straw.size() < 3: continue
		for i: int in Things.kinds[n].n:
			var g: int = Things.kinds[n].first + i
			var X := Things.xf(g)
			if Things.off[g] or Vector2(X.origin.x, X.origin.z).distance_to(at) > r: continue
			var R := by.keys().filter(func(q: Dictionary) -> bool:
				return straw.any(func(k: Array) -> bool:
					var p := X * Vector3(k[0], k[1], k[2])
					return Rect2(q.x0, q.z0, q.x1 - q.x0, q.z1 - q.z0).has_point(Houses.into(q, p.x, p.z))))
			if R.is_empty(): continue
			R.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a.x1 - a.x0) * (a.z1 - a.z0) > (b.x1 - b.x0) * (b.z1 - b.z0))
			by[R[0]].rooms = R
			by[R[0]].pieces = straw.map(func(k: Array) -> Dictionary: return {"g": -1, "p": X * Vector3(k[0], k[1], k[2]), "t": -1.0, "next": 0.0, "gone": false, "fl": null, "ridge": false})

# ---------------------------------------------------------------- what is burnt of a house in one shape: a map of the place, which its material reads (shaders/thing.gdshaderinc, MOSSY)

const SIDE := 512                 ## points of it to a side
const WIDE := 230.0               ## and how many metres that is
static var _map := PackedByteArray()
static var _pic: ImageTexture = null
static var _from := Vector2.ZERO
static var _whole: Shader = null  ## what throws a house's shadow as long as nothing burns: it looks into no map, and costs a village nothing
static var _new := false          ## something burned on since it was last sent

static func _clean_map() -> void:
	_map = PackedByteArray()
	_new = false
	if Main.it == null or Main.it.things == null or not Main.it.things.mats.has("home"): return
	Main.it.things.mats.home.set_shader_parameter("burnAt", Vector4.ZERO)
	if _whole: Main.it.things.mats.homeshadow.shader = _whole
	_whole = null

## Black from the middle of a piece outwards, and open where it is 1.
static func _char(k: Dictionary, much: float) -> void:
	if _map.is_empty():
		_map.resize(SIDE * SIDE)
		_from = Vector2(k.p.x, k.p.z) - Vector2.ONE * WIDE / 2.0
	var c := WIDE / SIDE
	var m := (Vector2(k.p.x, k.p.z) - _from) / c
	var n := ceili(2.3 / c)
	for j in range(maxi(0, int(m.y) - n), mini(SIDE, int(m.y) + n + 1)):
		for i in range(maxi(0, int(m.x) - n), mini(SIDE, int(m.x) + n + 1)):
			var v := int(255.0 * much * (1.0 - smoothstep(1.35, 2.3, Vector2(i + 0.5, j + 0.5).distance_to(m) * c)))
			if v > _map[j * SIDE + i]: _map[j * SIDE + i] = v
	_new = true

static func _send() -> void:
	if not _new: return
	_new = false
	var I := Image.create_from_data(SIDE, SIDE, false, Image.FORMAT_R8, _map)
	if _pic == null: _pic = ImageTexture.create_from_image(I)
	else: _pic.update(I)
	var mats: Dictionary = Main.it.things.mats
	if mats.homeshadow.shader != mats.homeburnt.shader:
		_whole = mats.homeshadow.shader
		mats.homeshadow.shader = mats.homeburnt.shader
	for M: ShaderMaterial in [mats.home, mats.homeshadow]:
		M.set_shader_parameter("burnt", _pic)
		M.set_shader_parameter("burnAt", Vector4(_from.x, _from.y, 1.0 / WIDE, 1.0))

static func burning() -> Array: return roofs.filter(func(r: Dictionary) -> bool: return r.on)
static func in_fire(room: Variant) -> bool: return room != null and roofs.any(func(r: Dictionary) -> bool: return r.on and _under(r, room))
static func _under(r: Dictionary, room: Variant) -> bool: return r.get("rooms", [r.room]).any(func(q: Dictionary) -> bool: return is_same(q, room))

## The nearest fire that still wants putting out, for one who stands there; null: none.
static func nearest(at: Vector2, far := 45.0) -> Variant:
	var best: Variant = null
	for r: Dictionary in roofs:
		if not r.on: continue
		var d := at.distance_to(Vector2(r.at.x, r.at.z))
		if d < far:
			far = d
			best = r
	return best

## Where one stands to throw water on it: before a wall, spread along it.
static func stand(r: Dictionary, i: int) -> Vector2:
	var b: Rect2 = r.box
	var south := i % 3 != 2
	return Houses.out_of(r.room, lerpf(b.position.x + 0.6, b.end.x - 0.6, fmod(0.21 + i * 0.38, 1.0)), b.end.y + 0.5 if south else b.position.y - 0.5)

## One pair of hands at work on it for so long.
static func douse(r: Dictionary, at: Vector2, dt: float) -> void:
	var best: Variant = null
	var m := 1e9
	for k: Dictionary in r.pieces:
		if k.t < 0.0 or k.gone: continue
		var d := at.distance_to(Vector2(k.p.x, k.p.z))
		if d < m:
			m = d
			best = k
	if best == null: return
	best.wet = float(best.get("wet", 0.0)) + dt
	if best.wet > DOUSE:
		best.t = -1.0
		best.wet = 0.0
		best.soaked = true
		_flame_off(best)
		Snd.at("bucket", best.p, 0.9)

# ---------------------------------------------------------------- lit

static func what(add: Callable, p: Vector3) -> void:
	if not Fight.torch_lit() or not _torch.is_empty() or Sky3.now.rain > 0.3: return
	var yaw: float = Main.it.view.yaw
	for r: Dictionary in roofs:
		if r.on: continue
		var b: Rect2 = r.box
		var q := Houses.into(r.room, p.x, p.z)
		var e := Houses.out_of(r.room, clampf(q.x, b.position.x, b.end.x), clampf(q.y, b.position.y, b.end.y))
		var d := e.distance_to(Vector2(p.x, p.z))
		if d > 4.0 or Houses.room_at(p.x, p.z) != null: continue
		if absf(angle_difference(yaw, atan2(r.at.x - p.x, r.at.z - p.z))) > 1.0: continue
		add.call("Throw the torch on the thatch", e.x, p.y + 1.6, e.y, d + 1.6, throw.bind(r))
		return

static func throw(r: Dictionary) -> void:
	var h: Hero = Main.it.hero
	h.act("throwAxe", {"track": "throwAxe", "dur": 0.8, "hit": 0.5, "k": 14.0})
	Play.later(0.35, func() -> void:
		var a := h.p + Vector3(sin(h.yaw) * 0.4, 1.8, cos(h.yaw) * 0.4)
		_fly(a, _piece_near(r, a), r)
		Play.pay({"torch": 1})
		Play.wear())

static func _piece_near(r: Dictionary, a: Vector3) -> Dictionary:
	var L: Array = r.pieces.filter(func(k: Dictionary) -> bool: return not k.ridge and not k.gone)
	L.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.p.distance_squared_to(a) < y.p.distance_squared_to(a))
	return L[0] if L.size() else r.pieces[0]

static func _fly(a: Vector3, k: Dictionary, r: Dictionary) -> void:
	var n := Node3D.new()
	n.add_child(Fig.thing("torch"))
	var f := Flame.make(0.35)
	f.position.y = 0.5
	n.add_child(f)
	Main.it.add_child(n)
	_torch = {"node": n, "a": a, "b": k.p + Vector3(0, 0.25, 0), "t": 0.0, "roof": r, "k": k}

static func light(r: Dictionary, k: Dictionary) -> void:
	if k.t >= 0.0 or k.gone or k.get("soaked", false): return
	k.t = 0.0
	k.next = randf_range(SPREADS[0], SPREADS[1]) * (0.55 if r.t < 9.0 or not r.on else 1.0)
	if r.on: return
	r.on = true
	r.t = 0.0
	r.light = Lights.source(Vector3(r.at.x, r.at.y + 0.6, r.at.z), 0.0, 22.0, Color(1.0, 0.55, 0.24), 0.5)
	r.smoke = Flame.smoke(2.4, true)
	r.smoke.position = r.at + Vector3(0, 0.6, 0)
	r.smoke.scale = Vector3.ONE * 1.8
	Main.it.add_child(r.smoke)
	Snd.at("roof_catch", k.p, 1.0)

# ---------------------------------------------------------------- each frame

static func tick(dt: float) -> void:
	if not _torch.is_empty():
		_torch.t += dt / 0.7
		var u: float = _torch.t
		_torch.node.position = (_torch.a as Vector3).lerp(_torch.b, u) + Vector3(0, 1.8 * u * (1.0 - u) * 2.0, 0)
		_torch.node.rotation = Vector3(u * 9.0, 0, 0)
		if u >= 1.0:
			_torch.node.queue_free()
			light(_torch.roof, _torch.k)
			_torch = {}
	_acc += dt
	if _acc < 0.1: return
	var s := _acc
	_acc = 0.0
	var rain: float = Sky3.now.rain
	for r: Dictionary in roofs: if r.on: _burn(r, s, rain)
	_send()

static func _burn(r: Dictionary, s: float, rain: float) -> void:
	r.t += s
	var hot := 0
	var left := 0
	for k: Dictionary in r.pieces:
		if k.gone: continue
		if k.t < 0.0:
			left += 1
			continue
		k.t += s * (1.0 - 0.7 * rain)
		if rain > 0.3 and randf() < s * 0.05:
			k.t = -1.0
			_flame_off(k)
			continue
		hot += 1
		var big := clampf(k.t / CATCH, 0.0, 1.0) * (1.0 - 0.6 * smoothstep(LASTS * 0.8, LASTS, k.t))
		_flame(k, big)
		if k.g < 0 and k.t - float(k.get("black", 0.0)) > 1.5:
			k.black = k.t
			_char(k, 0.62 * smoothstep(0.0, LASTS * 0.8, k.t))
		if k.t > k.next and rain < 0.3:
			k.next = k.t + randf_range(SPREADS[0], SPREADS[1]) * (0.55 if r.t < 9.0 else 1.0)      # dry thatch takes quickly, before anybody has fetched a bucket
			var near: Array = r.pieces.filter(func(o: Dictionary) -> bool: return o.t < 0.0 and not o.gone and not o.get("soaked", false) and o.p.distance_to(k.p) < 3.1)      # two metres along, or to the row above and below
			if near.size():
				var a: Dictionary = near[randi() % near.size()]
				var c: Dictionary = near[randi() % near.size()]
				light(r, a if a.p.y >= c.p.y else c)      # it climbs sooner than it creeps down
		if k.t > LASTS: _falls(r, k)
	r.light.e = clampf(hot / 5.0, 0.0, 1.0) * (2.6 + 0.4 * sin(r.t * 11.0) + 0.3 * sin(r.t * 17.3))
	(r.smoke as MeshInstance3D).set_instance_shader_parameter("much", clampf(hot / 4.0, 0.3, 2.4))
	if hot == 0:
		_out(r)
		return
	if hot > 5 and randf() < s * 0.10 and rain < 0.1: _leap(r)
	# it burns him who stands under it
	var h: Hero = Main.it.hero
	if hot > 3 and _under(r, Houses.room_at(h.p.x, h.p.z)) and not h.down:
		r.hurt = float(r.get("hurt", 0.0)) + s
		if r.hurt > 1.0:
			r.hurt = 0.0
			Play.S.hp = maxf(0.0, Play.S.hp - 5.0)
			if Play.S.hp <= 0.0: Play.die()
	if r.t > 6.0 and not r.told or int(r.t) % 9 == 0 and randf() < s:
		r.told = true
		Raid.fire(r)

static func _leap(r: Dictionary) -> void:
	for o: Dictionary in roofs:
		if o.on or is_same(o, r): continue
		var a := Houses.box(r.room).grow(1.3)
		var b := Houses.box(o.room).grow(1.3)
		var e := Vector2(maxf(0.0, maxf(b.position.x - a.end.x, a.position.x - b.end.x)), maxf(0.0, maxf(b.position.y - a.end.y, a.position.y - b.end.y)))
		if e.length() < LEAPS - 2.6:
			light(o, _piece_near(o, r.at))
			return

static func _flame(k: Dictionary, big: float) -> void:
	if k.fl == null:
		var n := 0
		for r: Dictionary in roofs: for q: Dictionary in r.pieces: if q.fl != null: n += 1
		if n >= MOST: return
		k.fl = Flame.make(1.0)
		k.fl.position = k.p + Vector3(randf_range(-0.4, 0.4), 0.05, randf_range(-0.4, 0.4))
		Main.it.add_child(k.fl)
	k.fl.set_instance_shader_parameter("size", 0.4 + 2.2 * big)

static func _flame_off(k: Dictionary) -> void:
	if k.fl != null and is_instance_valid(k.fl): k.fl.queue_free()
	k.fl = null

## A piece falls in: the thatch is gone, the rafters stand there black; and what was under it is lost.
static func _falls(r: Dictionary, k: Dictionary) -> void:
	k.gone = true
	k.t = -1.0
	_flame_off(k)
	if k.g < 0: _char(k, 1.0)
	else: Things.hide([Things._list[Things.kind_of[k.g]].name, Things.of_index(k.g).i])
	Snd.at("roof_fall", k.p, 0.8)
	if k.g >= 0 and not r.has("ribs"): _ribs(r)      # a house in one shape has its own rafters, and they stay
	var n: int = r.pieces.filter(func(q: Dictionary) -> bool: return q.gone).size()
	if n * 2 > r.pieces.size() and not r.get("lost", false):
		r.lost = true
		for q: Dictionary in r.get("rooms", [r.room]):
			RaidLoot.burnt(q)
			Raid.burnt.append(q)

## The black rafters, pair by pair along the house, with the ridge on them.
static func _ribs(r: Dictionary) -> void:
	var q: Dictionary = r.room
	var along: bool = q.x1 - q.x0 >= q.z1 - q.z0
	var W := RaidWall.Wood.new()
	var c := Color("2a211c")
	var y0: float = q.eave
	var y1: float = q.ridge if q.has("ridge") else q.eave + (q.z1 - q.z0 if along else q.x1 - q.x0) * 0.5
	var from: float = q.x0 if along else q.z0
	var to: float = q.x1 if along else q.z1
	var lo: float = q.z0 if along else q.x0
	var hi: float = q.z1 if along else q.x1
	var m := (lo + hi) / 2.0
	var at := func(u: float, v: float, y: float) -> Vector3: return Vector3(u, y - 0.12, v) if along else Vector3(v, y - 0.12, u)
	var n := maxi(2, roundi((to - from) / 1.5))
	for i in n + 1:
		var u := lerpf(from + 0.1, to - 0.1, float(i) / n)
		if i % 4 != 2: W.log(at.call(u, lo, y0), at.call(u, m, y1), 0.07, 0.055, c, 0.0, 6)
		if i % 5 != 3: W.log(at.call(u, hi, y0), at.call(u, m, y1), 0.07, 0.055, c, 0.0, 6)
	W.log(at.call(from, m, y1), at.call(to, m, y1), 0.08, 0.07, c, 0.0, 6)
	r.ribs = W.node()
	if q.has("a"):      # made as the house lies before it is turned, and turned with it
		var c0 := Vector3((q.x0 + q.x1) / 2.0, 0, (q.z0 + q.z1) / 2.0)
		r.ribs.transform = Transform3D(Basis(Vector3.UP, q.a), c0) * Transform3D(Basis.IDENTITY, -c0)

static func _out(r: Dictionary) -> void:
	r.on = false
	for k: Dictionary in r.pieces: _flame_off(k)
	if r.light != null: Lights.drop(r.light)
	r.light = null
	if r.smoke != null and is_instance_valid(r.smoke): r.smoke.queue_free()
	r.smoke = null
