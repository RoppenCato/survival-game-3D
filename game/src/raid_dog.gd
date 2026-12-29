class_name RaidDog
extends RaidMen
## A dog of the place: by night and by day it goes by its nose, and does not sleep. It barks where it smells him, which gets others out of bed; what quiets it is meat, and then it is his friend.

const NOSE := 11.0                ## so far, whichever way it looks; half of it when he comes bent
const EATS := 5.0
const MEAT := ["boarMeat", "venison", "meat", "roastBoar", "roastVenison", "wolfMeat"]
const THROWS := 14.0

var bribed := false
var _to_meat: Variant = null      ## the piece on the ground: {at, node}
var _eats := 0.0
var _bark := 0.0
var _teeth := 0.0

static func make(x: float, z: float, face_: float) -> RaidDog:
	var b := Beasts.make("wolf", x, z, {"once": true, "keep": true, "see": 0.0, "leash": 1e9, "home": 0.0, "den": [[x, z]], "wk": 1.0})
	b.K = b.K.merged({"n": "Dog", "hp": 32.0, "dmg": 6.0, "name": "dog"}, true)
	for q: String in ["fears", "flanks", "bites"]: b.K.erase(q)
	b.hp = 32.0
	b.most = 32.0
	b.fig.scale = Vector3.ONE * 0.74
	b.rng.seed = randi()
	b.st = "graze"
	var m := RaidDog.new(b)
	m.setup({"face": face_})
	Raid.men.append(m)
	return m

func sees(at: Vector3, bent: bool, _lit: bool) -> float:
	if bribed or _to_meat != null: return 0.0
	var far := NOSE * (0.5 if bent else 1.0)
	var d := b.p.distance_to(at)
	if d >= far: return 0.0
	if Houses.between(b.p.x, b.p.z, at.x, at.z, b.p.y + 0.4): d *= 1.6
	return clampf(1.0 - d / far, 0.0, 1.0)

func hears(at: Vector3, what: String) -> void:
	if bribed or what == "bark": return
	super(at, what)

func rouse_him(seen: bool) -> void:
	if bribed or mood == "roused": return
	mood = "roused"
	doubt = 1.0
	if seen: cry()

func cry() -> void:
	cried = Raid.clock
	Snd.at("dog_alarm", b.p + Vector3(0, 0.6, 0), 1.0, b.rng.randf_range(0.9, 1.1))
	Raid.noise(b.p, "bark", self)

## It stands and barks at whoever comes, and goes for him when he is close.
func at_him(dt: float) -> Array:
	_bark -= dt
	if _bark < 0.0:
		_bark = b.rng.randf_range(1.4, 2.4)
		cry()
	if b.st == "close" and b.td > 6.0 or b.st == "graze":
		b.st = "close"
		return [0.0, _toward(Vector2(foe.p.x, foe.p.z)), 7.0]
	return super(dt)

func gives_up() -> void: pass
func sees_fire(_r: Dictionary) -> void: _bark = 0.0

func plan(dt: float) -> Array:
	if _to_meat != null:
		var m := walk(Vector2(_to_meat.at.x, _to_meat.at.z), 3.4, dt, 0.75)
		if m[0] > 0.0: return m
		_eats += dt
		if _eats > EATS:
			if is_instance_valid(_to_meat.node): _to_meat.node.queue_free()
			_to_meat = null
			bribed = true
			mood = "calm"
			doubt = 0.0
		return [0.0, b.yaw, 0.0]
	if mood == "roused" and foe == null and Raid.clock - known > 4.0: mood = "calm"
	return super(dt)

func pose(_m: Variant, _dt: float) -> void: pass
func fights() -> bool: return true

## Meat thrown to it, while it has not yet gone for him.
static func what(add: Callable, p: Vector3) -> void:
	var it := ""
	for k: String in MEAT:
		if Play.count(k) > 0:
			it = k
			break
	if it == "": return
	for m: RaidMen in Raid.men:
		if not m is RaidDog or m.bribed or m._to_meat != null: continue
		var d := Vector2(m.b.p.x - p.x, m.b.p.z - p.z).length()
		var off := absf(angle_difference(Main.it.view.yaw, atan2(m.b.p.x - p.x, m.b.p.z - p.z)))
		if d < THROWS and off < 0.6 and not Houses.between(m.b.p.x, m.b.p.z, p.x, p.z, p.y + 0.5): add.call("Throw it some meat", m.b.p.x, m.b.p.y + 0.9, m.b.p.z, 1.9 + d * 0.02, _throw.bind(m, it))

static func _throw(m: RaidDog, it: String) -> void:
	Play.pay({it: 1})
	var h: Hero = Main.it.hero
	h.act("pickup", {"track": "pick", "dur": 0.5, "hit": 0.3, "k": 14.0})
	var e := Vector2(h.p.x - m.b.p.x, h.p.z - m.b.p.z).normalized() * 1.6
	var at := Vector3(m.b.p.x + e.x, 0, m.b.p.z + e.y)
	at.y = Land.height(at.x, at.z)
	var n := Fig.thing(Play.ITEM.get(it, {}).get("model", "boarMeat"))
	if n == null: n = Fig.thing("boarMeat")
	Main.it.add_child(n)
	n.position = at
	m._to_meat = {"at": at, "node": n}
	m._eats = 0.0
	m.foe = null
	m.mood = "wonder"
	m.b.st = "graze"
