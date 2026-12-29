class_name FellowWall
extends RefCounted
## The shield wall of his own (Lorne, LD's promise in quest.men: "A shield wall, when you call for it"; a word on G from three shields on): they close up shoulder to shoulder before him, shields up, and go as he goes, no faster than such
## a thing can. Arrows and blows that are meant for him find them. It is open again when he runs from it, sprints, or gives another word.

const LEAST := 3                  ## fewer than so many shields are no wall
const APART := 0.86               ## from man to man
const BEFORE := 1.7               ## so far before him it stands
const GOES := 2.7                 ## metres a second, all together
const TURNS := 1.1                ## and so quickly it swings round to where he looks
const LEAVES := 6.5               ## when he is so far from it, it is over

static var mid := Vector2.INF     ## the middle of it; INF: there is none
static var yaw := 0.0
static var state := ""            ## forms, stands
static var men: Array = []        ## the fellows in it, from left to right as it looks

static func start() -> void:
	mid = Vector2.INF
	state = ""
	men = []

static func may() -> bool: return shields().size() >= LEAST
static func shields() -> Array: return Fellow.standing().filter(func(f: Fellow) -> bool: return f.b.K.has("block"))

static func form() -> void:
	var h: Hero = Main.it.hero
	yaw = Main.it.view.yaw
	mid = Vector2(h.p.x, h.p.z) + Vector2(sin(yaw), cos(yaw)) * BEFORE
	state = "forms"
	men = shields()
	_order()
	Snd.at("shields_close", Vector3(mid.x, h.p.y + 1.2, mid.y), 1.0)

## Who stands furthest to the left goes there: nobody crosses another.
static func _order() -> void:
	var across := Vector2(cos(yaw), -sin(yaw))
	men.sort_custom(func(a: Fellow, b: Fellow) -> bool: return a.here().dot(across) < b.here().dot(across))

static func breaks() -> void:
	start()
	if Fellow.order.k == "wall": Fellow.order = {"k": "with"}

static func tick(dt: float) -> void:
	if state == "" or Fellow.order.k != "wall": 
		if state != "": start()
		return
	var h: Hero = Main.it.hero
	var at := Vector2(h.p.x, h.p.z)
	if h.down or h.speed > 5.4 or at.distance_to(mid) > LEAVES:
		breaks()
		return
	var had := men.size()
	men = men.filter(func(f: Fellow) -> bool: return is_instance_valid(f.b) and f.mood != "down")
	for f: Fellow in shields():      # one who is on his feet again takes the end that is nearer
		if men.has(f): continue
		men.append(f)
		_order()
	if men.size() < LEAST:
		breaks()
		return
	if men.size() < had: _order()
	var to: float = Main.it.view.yaw
	var off := angle_difference(yaw, to)
	if absf(off) > 0.30: yaw = wrapf(yaw + clampf(off, -TURNS * dt, TURNS * dt), -PI, PI)
	var goal := at + Vector2(sin(yaw), cos(yaw)) * BEFORE
	var e := goal - mid
	if e.length() > 0.12: mid += e.limit_length(GOES * dt)
	if state == "forms" and men.all(func(f: Fellow) -> bool: return f.here().distance_to(place(f)) < 0.7):
		state = "stands"
		Snd.at("shields_close", Vector3(mid.x, h.p.y + 1.2, mid.y), 1.0, 0.9)

## Where one of them stands in it; who has no shield stands behind.
static func place(f: Fellow) -> Vector2:
	var out := Vector2(sin(yaw), cos(yaw))
	var across := Vector2(cos(yaw), -sin(yaw))
	var i := men.find(f)
	if i >= 0:
		var u := i - (men.size() - 1) / 2.0
		return mid + across * u * APART - out * 0.07 * u * u      # bent a little back at the ends
	var L := Fellow.standing().filter(func(q: Fellow) -> bool: return not men.has(q))
	var n := L.find(f)
	return mid - out * (BEFORE + 0.5) + across * (1.5 + 0.9 * (n / 2)) * (1.0 if n % 2 else -1.0)
