class_name Crossing
extends RefCounted
## From one water to the next (Robin's chapter 2; the way of it is mine). Past the edge of a water, in the direction where another lies, the mist closes about the ship, the map's lettering says
## where he is coming to, some hours go, and he stands at the helm off the other water's shore with wind in the sail and everything he had with him. What belongs to a place stays there for him
## (OF_PLACE): the trees he felled, his houses, chests and graves. The rest is his and goes along.

const OF_PLACE := ["gone", "cook", "chest", "bed", "boat", "fog", "p", "built", "painted", "pins", "lying", "bodies", "here"]
const WAYS := {"north": Vector2(0, -1), "south": Vector2(0, 1), "east": Vector2(1, 0), "west": Vector2(-1, 0)}
const HALF := 62.0            ## degrees to either side of north or south that still lead there
const STEERS := 40.0          ## and so near it she must head where neither lies that way
const MIST := [150.0, 236.0]  ## metres from the last land: the mist begins to close, and is shut
const OVER := 24.0            ## and so much further on than the edge (Ship.OUT) she is across
const LANDFALL := 200.0       ## so far off the first shore she comes out of it
const HOURS := 4.0

static var mist := 0.0        ## how far it has closed, 0 to 1 (weather.gd lays it over the day's)
static var _going := false
static var _lifts := 0.0      ## seconds it still lies about her after she has come out of it

static func start() -> void:
	mist = 0.0
	_lifts = 0.0
	_going = false

## The water that lies the way a place is from the middle of this one, or "". Out at the side of it all, clear of every shore, it is the one she is steered for (yaw): nobody has to
## sail the whole length of the big island first to come north (Wayne, QA: six empty minutes).
static func next(x: float, z: float, yaw: Variant = null) -> String:
	var w := _way(x, z, yaw)
	return Waters.it.next[w] if w else ""

static func _way(x: float, z: float, yaw: Variant) -> String:
	var d := (Vector2(x, z) - _mid()).normalized()
	for w: String in Waters.it.next:
		if d.dot(WAYS[w]) > cos(deg_to_rad(HALF)) and Waters.there(Waters.it.next[w]): return w
	if yaw == null: return ""
	d = Vector2(sin(yaw), cos(yaw))
	for w: String in Waters.it.next:
		if d.dot(WAYS[w]) > cos(deg_to_rad(STEERS)) and Waters.there(Waters.it.next[w]): return w
	return ""

static func _mid() -> Vector2: return Vector2(Waters.it.heart[0], Waters.it.heart[1])

## Each frame he is under sail: so far from land, towards that water.
static func close(dt: float, off: float, to: String) -> void:
	_lifts = maxf(0.0, _lifts - dt)
	var want := maxf(smoothstep(MIST[0], MIST[1], off) if to else 0.0, smoothstep(0.0, 14.0, _lifts))
	mist = move_toward(mist, want, dt / 5.0)

static func go(to: String) -> void:
	if _going or to == "" or not Waters.there(to): return
	_going = true
	var b := Ship.at()
	var way := (Vector2(b.x, b.z) - _mid()).normalized() if b else Vector2(0, 1)
	if b and next(b.x, b.z) != to:
		var w := _way(b.x, b.z, b.yaw)
		if w: way = WAYS[w]
	UI.leave_for(func():
		Play.pack()
		var o := {"slot": Play.slot, "from": Waters.now, "way": way}
		o.save = over(Play.S, to, o)
		Main.pending = o
		Main.it.get_tree().reload_current_scene(), {"t": Waters.title(to), "x": Waters.under(to)})

## His game as it is when he has come to another water: what belongs to this place laid by under its name, what he left in the other taken up again.
## o is told what else the hours brought: a morning, and whether he has been there before.
static func over(S: Dictionary, to: String, o := {}) -> Dictionary:
	var F := Play.fresh()
	var laid := {}
	for k: String in OF_PLACE: laid[k] = S[k]
	laid.day = S.day.n + S.day.t / 24.0
	var there: Dictionary = S.places.get(to, {})
	S.places.erase(to)
	S.places[S.water] = laid
	S.water = to
	Fleet.along(S, to)      # the ship he sails goes with him, the others stay where they lie
	for k: String in OF_PLACE: S[k] = there.get(k, F[k])
	S.p = null           # at the helm, till he has set his foot ashore
	S.aboard = 0
	S.helm = null
	var was: float = S.day.t
	S.day.t = fposmod(was + HOURS, 24.0)
	o.morning = was < 6.1 and was + HOURS >= 6.1 or was + HOURS >= 30.1
	o.long = not there.is_empty()
	return S

## Off the first shore he comes to when he sails in from that side: {x, z, yaw}. way: from the middle of the water out to where he comes from.
static func landfall(way: Vector2) -> Dictionary:
	if Waters.it.has("landfall"): return {"x": Waters.it.landfall[0], "z": Waters.it.landfall[1], "yaw": Waters.it.landfall[2]}      # where every skipper who knows this water comes in: before its great harbour
	var mid := _mid()
	var first := {}
	for turn: float in [0.0, 5.0, -5.0, 10.0, -10.0, 15.0, -15.0, 20.0, -20.0]:      # a little to the side, if a skerry lies there
		var u := way.rotated(deg_to_rad(turn))
		var r := Vector2(Waters.it.reach[0], Waters.it.reach[1]).length() + LANDFALL      # no further out: the cave has its place in the far east
		while r > 60.0 and Land.coast(mid.x + u.x * r, mid.y + u.y * r) < -LANDFALL: r -= 6.0
		var at := mid + u * r
		var o := {"x": at.x, "z": at.y, "yaw": atan2(-u.x, -u.y)}
		if first.is_empty(): first = o
		if _open(at, -u): return o
	return first

## Whether the water is deep about a place and for a while ahead of it.
static func _open(at: Vector2, ahead: Vector2) -> bool:
	for k in 6:
		var m := at + ahead * k * 18.0
		for i in 12:
			for r: float in [8.0, 20.0, 34.0]:
				var q := m + Vector2.from_angle(i * TAU / 12.0) * r
				if Land.height(q.x, q.y) > -2.5: return false
	return true

## The world of the new water stands: she comes out of the mist with him at the helm.
static func arrive(from: Dictionary) -> void:
	var way: Vector2 = -(from.way as Vector2)
	var q := landfall(way)
	Ship.put(q.x, q.z, q.yaw)
	Ship.helm(1)
	mist = 1.0
	_lifts = 16.0
	if from.get("long"): Cooking.done_all()      # nothing burns: what he left over a fire is done
	if from.get("morning"): Play.new_day(null)
	else:
		Gather.regrow()
		Cave.regrow()
	var name_ := Waters.title()
	Play.later(2.6, func(): UI.card(name_, Waters.under()))
	if not Play.S.did.has("water:" + Waters.now): Play.did("water:" + Waters.now)
	Play.save()

## Where he wakes when he has no bed in a water that is not home: on the shore nearest his ship. {x, z}
static func shore() -> Dictionary:
	var b := Ship.at()
	if b == null: return {"x": Main.it.wake.x, "z": Main.it.wake.z}
	var way := Frost.landward(b.x, b.z)
	var at := Vector2(b.x, b.z)
	for i in 500:
		if Land.coast(at.x, at.y) > 2.5: break
		at += way
		if i % 5 == 0: way = Frost.landward(at.x, at.y)
	return {"x": at.x, "z": at.y} if Land.coast(at.x, at.y) > 0.0 else {"x": Main.it.wake.x, "z": Main.it.wake.z}
