class_name Errand
extends RefCounted
## The runner of the errands (src/acts.gd): who goes where next, with what in the arms, does what there, for how long and with whom. It knows no village and no body: whoever has people (folk.gd the villages, hird_home.gd his
## own ground, wayside.gd a camp) gives it a Ground, asks next() whenever one of them has nothing more to do where he is, walks him there by his own ways, says arrives() and lets him stand for One.stay seconds.
## The places coordinate, the people do not haggle: a place says who has it (Place.by), a thing how many may be at it, and whoever finds it taken does something else. Nobody waits longer than WAIT.
## No line of it touches the scene: tests/errand_test.gd runs it bare, thousands of days in a minute.
##
##   plan(q)          once, when he is known: what he may ever do, and his habits
##   next(g, q)       what now: the next step of his errand, or a new one. The place, or null (it is night, or there is nothing here for him). One.load, hold, does, tool, sits, gait, stay say the rest
##   midway(g, q)     the same for when a village wakes: somewhere in the middle of something, never at its beginning
##   arrives(g, q)    he is there
##   waits(q)         he is spoken with, or somebody is on the way to him: he stays, whatever his time
##   drop(g, q)       broken off (a fight, a post, the night): his places are free again; gives back what he had in his arms
##   one.now          over -1: he stays so many seconds from this moment and no longer. Whoever has him looks at it every frame
##   turns(g, q)      the weather has turned: whether he goes on with what he is at

const WAIT := 6.0                 ## seconds one stands before a well that is taken; then he does without
const FAR := 70.0                 ## further than that nobody goes for a thing, if the step does not say
const TRIES := 7                  ## errands looked into before he only strolls
const LATE := 1.8                 ## hours a habit may be late before it is left for the day
const BED := 22.1                 ## the hour they go to bed, each by his own clock
const NOT_YET := ["water", "door", "pour", "wares"]      ## these are taken when he comes to that step, not from the beginning: one is there for seconds only, and a well was held for two minutes by whoever had thought of it
const EMPTY := 7.0                ## seconds one stands about with nothing in his hands and nobody to talk to

class Thing:                      ## what has places
	var n := ""
	var most := 1
	var full := false             ## a line with washing on it
	var at := Vector2.ZERO
	var kin: Array = []           ## its places
	var keeper: One = null        ## a stall: who has it in his care now, since what hour,
	var since := 0.0
	var last: One = null          ## who had it last
	var relief: One = null        ## and who is on his way to take it over

class Place:                      ## where one stands or sits
	var x := 0.0
	var z := 0.0
	var yaw := 0.0
	var is_ := ""                 ## what it is good for (`to` in acts.gd)
	var work := ""                ## what is done there
	var clip := ""                ## or a movement: "eat", "bless", "tend"
	var tool := ""
	var sit := false
	var high := 0.45              ## a seat's height
	var up := 0.0                 ## the hands so much higher or lower
	var open := true              ## under the sky
	var from := Vector2.INF       ## the free square from which one steps to it, where it is none itself: a bench against a wall, the water's edge
	var thing: Thing = null
	var by: One = null            ## who has it, there or on his way
	var near: Array = []          ## others so close that only one of them can be used
	var one: One = null           ## it is by somebody, to talk
	var home: Variant = null      ## the house it is in, or by
	var shared := false           ## and that house is anybody's
	var bed: Variant = null       ## {x, y, z, a}
	var role := ""                ## whose work it is, for those who place people themselves
	var own := false
	var pull := 0.0               ## how near the middle of the ground it lies, out of doors: 1 round the fire and the well, 0 from thirty metres off (neighbours)
	var with_: Place = null       ## it is beside whoever has that one: his kin at what they do, somebody whose work he looks at
	var more := {}                ## what whoever made it knows of it besides (a place to fish at: Shoals.stands_at)

class One:                        ## one of the people, as the runner knows him
	var n := ""
	var who: Variant = null       ## what whoever gave him has of his own to know him by: nothing of it is asked here
	var tags := PackedStringArray()      ## his calling, "man", "woman", "old", "child", "keeper" (he has a stall of his own)
	var seed_ := 0
	var home: Variant = null
	var mine: Place = null        ## where he is by day more often than not
	var shift := 0.0              ## hours his clock is off the others': ten to forty minutes, before or after
	var late := 20.0              ## when he goes home of an evening
	var up_at := 5.2              ## when he gets up and goes to bed, by his own clock
	var bed_at := BED
	var kin: Array[One] = []      ## whose child he is: whom he goes about with
	var young: Array[One] = []    ## or whose parent
	var fellow: One = null        ## with whom he plays: the two run the same way (`game`)
	var side := 0                 ## which of the two he is
	var runs := false             ## he runs there
	var x := 0.0                  ## where he is: whoever has him keeps it so
	var z := 0.0
	var yaw := 0.0
	var can := PackedStringArray()
	var plan: Array = []          ## [hour, errand, the day it was last done]
	# what he is at
	var act := ""                 ## the errand, "" when none
	var row := {}
	var steps: Array = []
	var k := -1
	var at: Array = []            ## the places of its steps, null where one is left out
	var place: Place = null
	var here := false             ## he is there
	var does := ""
	var tool := ""
	var hold := ""                ## in his hand on the way, and there
	var load := ""                ## in his arms on the way
	var sits := false
	var gait := 1.0
	var stay := 0.0
	var now := -1.0               ## seconds he is to stay from this moment, when that has changed under way (a keeper asked to come round, two who begin to bargain): whoever has him takes it up and sets it to -1
	var what := ""                ## what he takes up or sets down there
	var mate: One = null          ## whom he talks with
	var called: One = null        ## who is on his way to him
	var to: One = null            ## or he on his: a keeper who comes round his stall
	var waited := 0.0
	var owl := false              ## one of the two who sit by the fire till late
	var stall: Thing = null       ## which stall he keeps, or is to take over
	var them := Vector2.INF       ## where those are whom his errand needs (`needs`, `hearers`): its first place is taken near them
	var goes := false             ## somebody has come to take it over: he leaves after this
	var last := ""
	var recent := PackedStringArray()
	var done := {}                ## errand: when it was last ended, in hours since the first day
	var times := {}               ## errand: [day, how often]

class Ground:                     ## what a village, or his own home, is to the runner
	var net: Net = null           ## its ways, for a place beside somebody; null: anywhere will do
	var has := {}                 ## what there is to go to: a word of acts.gd: [Place]
	var who: Array[One] = []
	var hour := 12.0
	var day := 0
	var season := "summer"
	var wet := false
	var storm := false
	var him := Vector2.INF        ## the hero: nobody goes to a place he stands at
	var look := Vector2.ZERO      ## and which way he looks
	var mid := Vector2.INF        ## where they come together: INF: nowhere
	var aim := 0                  ## so many of them belong there by day; with fewer it draws the stronger
	var want := 0.0               ## how much it lacks them just now, 0 to 1 (_choose)
	var central := {}             ## for each word of `has`, how near the middle the nearest of these lies (Place.pull)
	var stalls: Array[Thing] = [] ## what has goods laid out and a place behind it
	var leaves := Callable()      ## called with (what, Place, One) when a step has left something
	var lost := 0                 ## steps left out because their place was taken for good (tests)

static var rnd := RandomNumberGenerator.new()

# ---------------------------------------------------------------- who he is

## What he may ever do, and his fixed hours: those of Acts.DAY, and three habits, by hand (Acts.HABIT) or by his number.
static func plan(q: One) -> void:
	q.can = Acts.open_to(q.tags)
	q.plan = []
	for p: Array in Acts.DAY: if p[1] in q.can: q.plan.append([maxf(p[0], q.up_at) if p[1] == "up" else p[0], p[1], -1])
	var own: Array = Acts.HABIT.get(q.n, []) if not q.tags.has("child") else [[9.9, "chase"], [13.2, "chase"], [16.2, "chase"]]
	if own.is_empty() and q.tags.size():
		var r := RandomNumberGenerator.new()
		r.seed = q.seed_ * 7919 + 13
		var L := Array(q.can).filter(func(n: String) -> bool: return Acts.row(n).w > 0.0 and not n in ["stall", "sell", "smith", "take_in"])
		for h: float in [6.4, 11.4, 15.2]:
			var t := h + r.randf() * 1.6
			var F := L.filter(func(n: String) -> bool: return Acts.row(n).h[0] <= t and Acts.row(n).h[1] > t)
			if F.is_empty(): continue
			var n: String = F[r.randi() % F.size()]
			L.erase(n)
			own = own + [[t, n]]
	for p: Array in own: if p[1] in q.can: q.plan.append([p[0], p[1], -1])
	q.plan.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	q.shift = (1.0 if q.seed_ % 2 else -1.0) * (0.17 + 0.5 * fposmod(q.seed_ * 0.618, 1.0))
	q.late = 19.3 + 2.0 * fposmod(q.seed_ * 0.618 + 0.35, 1.0) if not q.tags.has("child") else q.bed_at - 0.9

static func clock(g: Ground, q: One) -> float: return g.hour + q.shift

static func asleep(g: Ground, q: One) -> bool:
	var t := clock(g, q)
	return t < q.up_at or t > q.bed_at or g.hour > (23.0 if q.owl else 22.6)

# ---------------------------------------------------------------- what now

static func next(g: Ground, q: One) -> Place:
	if q.act:
		var p := _go_on(g, q)
		if p: return p
		end(g, q)
	return _choose(g, q)

static func midway(g: Ground, q: One) -> Place:
	var p := next(g, q)
	while p and rnd.randf() < 0.55:
		q.here = true
		var on := _go_on(g, q, false)
		if on == null: break
		p = on
	q.stay *= rnd.randf_range(0.1, 1.0)
	return p

static func arrives(g: Ground, q: One) -> void:
	q.here = true
	if q.k >= 0 and q.k < q.steps.size() and q.steps[q.k].has("begins"): _leave(g, q, q.steps[q.k].begins, true)
	if q.row.has("game") and q.fellow: return _turn(q)
	if q.stall: _at_the_stall(g, q)
	elif q.place and q.place.is_ == "wares" and q.place.thing and q.place.thing.keeper:      # who sits behind it gets up for a buyer
		var o := q.place.thing.keeper
		if o.here and o.place.is_ == "stool" and o.does != "eat_bowl" and o.mate == null: o.now = 0.4
	if q.place and q.place.with_:
		if q.place.with_.by == null or q.place.with_.by.place != q.place.with_: q.stay = 0.4      # gone meanwhile: after them
		elif q.place.with_.by.does in Acts.HELPS: q.does = q.place.with_.by.does
		return
	var o: One = q.place.one if q.place else null
	if q.k >= 0 and q.k < q.steps.size() and q.steps[q.k].has("two"): _halves(g, q, q.steps[q.k])
	elif o:
		o.called = null
		if q.k >= 0 and q.k < q.steps.size() and q.steps[q.k].get("wakes"):      # a hand on his shoulder: he sleeps till it is there
			if o.here and o.does == "doze": o.now = q.stay + 1.5
			else: q.stay = 0.6
		elif q.row.has("game"):
			q.place.one = null
			q.stay = 0.4
			if o.here and o.mate == null and Vector2(o.x, o.z).distance_to(Vector2(q.place.x, q.place.z)) < 2.4: _play(g, q, o)
		elif o.here and o.mate == null and Vector2(o.x, o.z).distance_to(Vector2(q.place.x, q.place.z)) < 2.4:
			_pair(q, o)
			if o.does == "doze":
				o.does = ""
				o.now = q.stay + 0.5
			if q.tags.has("woman") and rnd.randf() < 0.6: q.does = "spin"      # her hands have it with every talk
		else: q.stay = 1.0      # gone meanwhile
	elif q.does == "bargain":
		if q.to == null and q.steps[q.k].has("asks"): _ask_round(g, q)
		elif q.to == null:      # a keeper who came round for one who has gone meanwhile: back to his goods
			q.does = ""
			q.stay = 0.5
		elif q.to.here and q.to.does == "bargain": _agree(q, q.to)
	elif q.does == "chat":
		var s := _by(g, q, 2.2, func(w: One) -> bool: return w.act == q.act or _of_one(w, q.place))
		if s: _pair(q, s)
		else: q.does = _alone(q)

## Two who do different halves of one doing, over one thing (`two`: a game on a board, dice). None sets out on it unless somebody has the time for it now; that one is called at once, and both go there. Who comes first waits; when both are there each has his own half, and they rise together.
static func _halves(g: Ground, q: One, s: Dictionary) -> void:
	var o: One = null
	for w in g.who: if w != q and w.act == q.act and w.mate == null and w.place and w.place.thing == q.place.thing: o = w
	if o and o.here:
		for w: One in [q, o]:
			if w.to and w.to.called == w: w.to.called = null
			w.to = null
		_pair(o, q)
		o.does = s.two[0]
		q.does = s.two[1]
		o.now = q.stay
		return
	q.stay = WAIT * 5.0 if o or q.called or _calls(g, q, s) else 0.5

## Somebody within 30 m of there who could come to it now, by the hour and by himself.
static func _free_for(g: Ground, q: One, n: String, at: Vector2) -> One:
	var w: One = null
	for o in g.who:
		if o == q or not o.here or o.mate or o.called or o.to or o.fellow or o.stall or o.place == null or o.place.bed != null or not n in o.can or o.act in Acts.KEEPS or _by_two(o) or asleep(g, o): continue
		var d := Vector2(o.x, o.z).distance_to(at)
		if d < 30.0 and (w == null or d < Vector2(w.x, w.z).distance_to(at)) and _weight(g, o, n, clock(g, o), true) > 0.0: w = o
	return w

## He whom it falls to leaves what he is at and comes.
static func _calls(g: Ground, q: One, s: Dictionary) -> bool:
	var at: Place = q.at[q.k]
	var to: Place = null
	for p: Place in at.thing.kin if at.thing else []: if p != at and p.is_ == at.is_ and (p.by == null or p.by == q) and not g.who.any(func(o: One) -> bool: return o != q and _in_his_way(o, p)): to = p
	var w := _free_for(g, q, q.act, Vector2(at.x, at.z)) if to else null
	if w == null: return false
	end(g, w)
	w.act = q.act
	w.row = q.row
	w.steps = [s]
	w.at = [to]
	w.k = -1
	to.by = w
	w.to = q
	q.called = w
	w.now = 0.3
	return true

static func _by_two(q: One) -> bool: return q.k >= 0 and q.k < q.steps.size() and q.steps[q.k].has("two")

## The two of them at the end of the stall, face to face: till the hands are shaken.
static func _agree(a: One, b: One) -> void:
	a.to = null
	b.called = null
	_pair(a, b)
	a.stay = BARGAIN
	b.stay = BARGAIN
	a.now = BARGAIN
	b.now = BARGAIN

const BARGAIN := 23.0

## Whoever keeps the stall is asked to come round to its end; he goes back to his place afterwards.
static func _ask_round(g: Ground, q: One) -> void:
	var s := _keeper(g, q, q.steps[q.k])
	var to: Place = null
	for p: Place in q.place.thing.kin if q.place.thing else []:
		if p != q.place and p.is_ == q.place.is_ and p.by == null and Vector2(p.x, p.z).distance_to(Vector2(q.place.x, q.place.z)) < 1.4: to = p
	if s == null or to == null:
		q.does = ""
		q.stay = 0.5
		return
	s.steps = s.steps.slice(0, s.k + 1) + [{"to": to.is_, "do": "bargain", "t": [BARGAIN, BARGAIN]}, {"to": s.place.is_, "same_as": s.k, "do": s.does, "t": [30, 50]}]
	s.at = s.at.slice(0, s.k + 1) + [to, s.place]
	to.by = s
	s.now = 0.0
	s.to = q
	q.called = s

static func _keeper(g: Ground, q: One, s: Dictionary) -> One:
	for o in g.who:
		if o != q and o.here and o.mate == null and o.called == null and o.to == null and o.place and o.place.is_ in s.asks and absf(o.x - q.place.x) < 5.0 and absf(o.z - q.place.z) < 5.0: return o
	return null

## What the hands do at a lantern or under the eaves till somebody comes.
static func _alone(q: One) -> String: return "spin" if q.tags.has("woman") else "drink" if q.place and q.place.is_ == "paving" else "mend"

static func _of_one(w: One, p: Place) -> bool: return p.thing != null and w.place != null and w.place.thing == p.thing

## Two at play have come to a turn of their way: who is there first waits for the other. Then one runs and the other after, close behind; at every third turn he is caught, and it is the other way about.
static func _turn(q: One) -> void:
	var o := q.fellow
	q.stay = 14.0
	if o == null or o.fellow != q:
		q.stay = 0.4
		return
	if not o.here or o.k != q.k: return
	if q.k == 0 or q.k == q.steps.size() - 1:      # what are we to play; and out of breath
		_pair(q, o)
		q.now = rnd.randf_range(2.6, 4.0) if q.k == 0 else rnd.randf_range(9.0, 14.0)
		o.now = q.now + rnd.randf_range(0.5, 0.8)
		return
	var flees := q if (q.k - 1) / 3 % 2 == q.side else o
	flees.now = rnd.randf_range(1.3, 2.0) if (q.k - 1) % 3 == 0 and q.k > 1 else rnd.randf_range(0.15, 0.5)
	flees.fellow.now = flees.now + rnd.randf_range(0.5, 0.85)

static func waits(q: One) -> bool: return q.called != null or q.mate != null and q.mate.place != null and q.mate.place.one == q

static func drop(_g: Ground, q: One) -> String:
	var had := q.load if q.act and not q.here else ""
	if q.act: end(_g, q)
	return had

## No way leads there: nobody is sent to that place again.
static func no_way(g: Ground, q: One) -> void:
	if q.place and g.has.has(q.place.is_): g.has[q.place.is_].erase(q.place)
	end(g, q)

static func turns(g: Ground, q: One) -> bool:
	return q.act == "" or not g.wet or q.row.get("wet", 0.0) > 0.0 and not (q.sits and q.place.open)

## He is through with it, or it is broken off.
static func end(g: Ground, q: One) -> void:
	for p: Place in q.at: if p and p.by == q: p.by = null
	if q.place and q.place.by == q: q.place.by = null
	if q.place and q.place.one and q.place.one.called == q: q.place.one.called = null
	_part(q)
	_lets_go(q)
	if q.does != "": for o in g.who:      # the tale is told: those who came for it go their ways
		if o != q and o.here and o.row.has("needs") and q.does in o.row.needs and absf(o.x - q.x) < THEM + 3.0 and absf(o.z - q.z) < THEM + 3.0: o.now = rnd.randf_range(0.6, 5.0)
	if q.to:
		if q.to.called == q: q.to.called = null
		q.to = null
	if q.called and q.called.to == q:
		q.called.to = null
		q.called = null
	if q.fellow:      # one alone does not play on
		if q.fellow.fellow == q:
			q.fellow.fellow = null
			q.fellow.now = 0.3
		q.fellow = null
	q.now = -1.0
	var t := g.day * 24.0 + g.hour
	q.done[q.act] = t
	q.last = q.act
	q.recent.append(q.act)
	if q.recent.size() > 4: q.recent.remove_at(0)
	q.act = ""
	q.row = {}
	q.steps = []
	q.at = []
	q.k = -1
	q.place = null
	q.here = false
	_bare(q)

static func _bare(q: One) -> void:
	q.does = ""
	q.what = ""
	q.tool = ""
	q.hold = ""
	q.load = ""
	q.sits = false
	q.gait = 1.0
	q.runs = false
	q.waited = 0.0

static func _pair(a: One, b: One) -> void:
	a.mate = b
	b.mate = a

static func _part(q: One) -> void:
	if q.mate and q.mate.mate == q:
		if q.mate.does == "chat": q.mate.does = _alone(q.mate)
		if _by_two(q.mate): q.mate.now = rnd.randf_range(0.3, 1.0)
		q.mate.mate = null
	q.mate = null

static func _by(g: Ground, q: One, r: float, good: Callable) -> One:
	for o in g.who: if o != q and o.here and o.mate == null and absf(o.x - q.place.x) < r and absf(o.z - q.place.z) < r and good.call(o): return o
	return null

# ---------------------------------------------------------------- the steps

## The next step of what he is at; null when there is none more.
static func _go_on(g: Ground, q: One, leaves := true) -> Place:
	if q.k >= 0 and q.row.has("game") and q.fellow == null: return null
	if q.goes and q.act == "sell": return null
	if q.k >= 0 and q.here:
		_part(q)
		var s: Dictionary = q.steps[q.k]
		if s.has("leave") and q.waited == 0.0: _leave(g, q, s.leave, leaves)
	if g.wet and q.row.get("wet", 0.0) == 0.0:
		if q.row.has("rain") and q.steps != q.row.rain and q.k + 1 < q.steps.size() and q.steps[q.k + 1].has("load"): _instead(g, q, q.row.rain)      # the washing goes home again
		elif q.k + 1 >= q.steps.size() or not q.steps[q.k + 1].has("load"): return null      # what is in his arms is brought where it was going; the rest is left
	while q.k + 1 < q.steps.size():
		var s: Dictionary = q.steps[q.k + 1]
		var p: Place = q.at[q.k + 1] if not s.to in BESIDE else _find(g, q, s, Vector2(q.x, q.z), [])
		if p and s.has("asks") and _keeper(g, q, s) == null: p = null      # nobody there to bargain with
		if p and p.by != q and not q.row.has("game") and (_taken(g, q, p) or s.to in NOT_YET and g.who.any(func(o: One) -> bool: return o != q and _in_his_way(o, p))):
			var o := _find(g, q, s, _by_what(q, s), q.at.slice(0, q.k + 1))
			if o: p = o
			elif q.waited < WAIT and q.k >= 0 and q.place and p.thing != null:      # it is taken: he stands a moment where he is
				q.waited += 2.0
				q.stay = 2.0
				q.does = ""
				q.here = false      # until he is told that he has come: else he could be called away in between, with no place to come to
				return q.place
			else:
				p = null
				g.lost += 1
		q.k += 1
		q.waited = 0.0
		if p == null: continue
		q.at[q.k] = p
		_sends(q, s, p)
		q.what = q.load if q.does == "set_down" else q.steps[q.k + 1].get("load", "") if q.does == "take_up" and q.k + 1 < q.steps.size() else ""
		return p
	return null

static func _instead(g: Ground, q: One, L: Array) -> void:
	for i in range(q.k + 1, q.at.size()): if q.at[i] and q.at[i].by == q and q.at[i] != q.place: q.at[i].by = null
	q.steps = L
	q.at = _lay(g, q, L)
	q.k = -1
	if q.at.is_empty(): q.steps = []

static func _sends(q: One, s: Dictionary, p: Place) -> Place:
	if q.place and q.place != p and q.place.by == q and not q.at.slice(q.k).has(q.place): q.place.by = null
	p.by = q
	q.place = p
	q.here = false
	q.does = s.get("do", p.work)
	if q.does == "" and q.act == "indoors" and not p.sit: q.does = "shelters"      # he waits the rain out at his own door
	q.tool = s.get("tool", p.tool if q.does == p.work else "")
	q.hold = s.get("hold", "")
	q.load = s.get("load", "")
	q.gait = s.get("gait", 1.0)
	q.runs = s.get("run", false)
	q.sits = p.sit
	for c in q.young: if c.here and c.place and c.place.with_ and c.place.with_ != p: c.now = rnd.randf_range(0.2, 1.1)      # they come after
	q.stay = rnd.randf_range(s.t[0], s.t[1])
	var once := Acts.once(q.does)      # what is done once takes the time it takes
	if once > 0.0: q.stay = once + rnd.randf_range(0.2, 1.0)
	return p

## What a step leaves: the washing on the line is known to the thing itself, all else only to whoever draws it.
static func _leave(g: Ground, q: One, what: String, said: bool) -> void:
	if what in ["line", "fills"] and q.place.thing: q.place.thing.full = true
	elif what in ["bare", "empties"] and q.place.thing: q.place.thing.full = false
	if said and g.leaves.is_valid(): g.leaves.call(what, q.place, q)

# ---------------------------------------------------------------- choosing

static func _choose(g: Ground, q: One) -> Place:
	var t := clock(g, q)
	if asleep(g, q): return null
	if g.storm: return _stroll(g, q)
	g.want = _lacks(g, q)
	var kept := _to_the_stall(g, q, t)
	if kept == null: kept = _to_the_pot(g, q, t)
	if kept: return kept
	var market := fair(g)
	if market and q.tags.has("keeper") and "stall" in q.can and rnd.randf() < 0.9:      # everybody is out to buy: they stay by their goods
		var s := _begin(g, q, "stall")
		if s: return s
	for p: Array in q.plan:
		if p[2] == g.day or t < p[0] or t > p[0] + LATE: continue
		var eats: bool = p[1] in ["up", "meal", "supper"]
		if market and not eats and _midmost(g, Acts.row(p[1])) < NEAR_IT: continue
		if not eats and g.want >= 1.0 and t < p[0] + LATE * 0.6 and _midmost(g, Acts.row(p[1])) < 0.3: continue      # nobody at all is in the middle: what leads away can wait a little
		if not eats: p[2] = g.day      # a habit that cannot be is left for the day; a meal is waited for
		if g.wet and not eats and Acts.row(p[1]).get("wet", 0.0) == 0.0: continue
		var s: Place = null
		if market and p[1] == "meal" and rnd.randf() < 0.8: s = _begin(g, q, "bite")
		if s == null and p[1] in ["meal", "supper"] and g.has.has("bowls") and rnd.randf() < 0.5: s = _begin(g, q, "bowl")      # out of the pot that is for all, standing round it
		if s == null and _in_season(g, Acts.row(p[1])): s = _begin(g, q, p[1])
		if s:
			p[2] = g.day
			return s
	if q.owl and g.hour > 20.8 and not g.wet:      # two of them sit on by the fire
		var s := _begin(g, q, "fireside")
		if s: return s
	if t > q.late and not q.owl or t < 6.2 and g.wet:
		var s := _begin(g, q, "home")
		if s: return s
	var names := PackedStringArray()
	var weights := PackedFloat32Array()
	for n in q.can:
		var w := _weight(g, q, n, t)
		if w <= 0.0: continue
		names.append(n)
		weights.append(w)
	for i in TRIES:
		if names.is_empty(): break
		var j := rnd.rand_weighted(weights)
		if j < 0: break
		var s := _begin(g, q, names[j])
		if s: return s
		names.remove_at(j)
		weights.remove_at(j)
	return _stroll(g, q)

# ---- the middle of the place, and its stalls

## How empty the middle is, 0 to 1: he himself is not counted.
static func _lacks(g: Ground, q: One) -> float:
	if g.aim == 0 or g.mid == Vector2.INF: return 0.0
	var n := 0
	var market := fair(g)
	for o in g.who:
		if o == q or not market and o.tags.has("keeper"): continue
		var at := Vector2(o.place.x, o.place.z) if o.place else Vector2(o.x, o.z)
		n += int(at.distance_squared_to(g.mid) < NIGH * NIGH)
	return clampf(1.2 * (1.0 - float(n) / (FILL if market else g.aim)), 0.0, 1.0)
const NIGH := 22.0

## The market's hours (Angus, GD, after what Robin asked of the towns): where so many stalls stand together the whole town is out from half past nine to two, and most of what leads away from the middle waits. Those of the quarters round it come as well (src/fair.gd).
const FAIR := [9.5, 14.0]
const STALLS := 8                 ## so many make a market
const FILL := 24                  ## and so many belong there then
const NEAR_IT := 0.4              ## what lies nearer the middle than that (Place.pull) is in it

static func fair(g: Ground) -> bool: return not g.wet and g.hour > FAIR[0] - 0.3 and g.hour < FAIR[1] and g.stalls.size() >= STALLS

## Whether the errand's longest step can be done in the middle.
static func _midmost(g: Ground, r: Dictionary) -> float:
	if r.has("game"): return 1.0
	var best := {}
	for s: Dictionary in r.steps: if best.is_empty() or s.t[1] > best.t[1]: best = s
	return 0.0 if best.is_empty() else 0.6 if best.to == "one" else g.central.get(best.to, 0.0)

## Whether the hero has him in sight now.
static func _seen(g: Ground, q: One) -> bool:
	if g.him == Vector2.INF: return false
	var to := Vector2(q.x, q.z) - g.him
	return to.length() < 6.0 or to.length() < 60.0 and to.normalized().dot(g.look) > 0.45

const OPEN := [7.9, 18.3]         ## the hours the goods lie out
const TURN := 2.2                 ## hours one keeps a stall before somebody of his takes it over

## Where there is one pot for all, there is always one who stirs it: the next sets out before the last has gone, one from near by if there is any.
static func _to_the_pot(g: Ground, q: One, t: float) -> Place:
	if not g.has.has("great_pot") or not "great_pot" in q.can or q.last == "great_pot" or q.can.has("sell"): return null
	var h: Array = Acts.row("great_pot").h
	if t < h[0] or t > h[1] or g.who.any(func(o: One) -> bool: return o != q and o.act == "great_pot" and (not o.here or o.stay > SOON)): return null
	var off := func(o: One) -> float: return Vector2(o.x, o.z).distance_to(Vector2(g.has.great_pot[0].x, g.has.great_pot[0].z))
	if off.call(q) > 40.0 and g.who.any(func(o: One) -> bool: return o != q and off.call(o) < 25.0 and o.here and o.stay < SOON and "great_pot" in o.can and o.last != "great_pot" and not asleep(g, o)): return null
	return _begin(g, q, "great_pot")
const SOON := 25.0

## Goods that lie out have somebody by them: whoever may keep a stall and is free goes to one that has nobody, before anything else. He stays, and eats there, until one of the others comes to take it over.
static func _to_the_stall(g: Ground, q: One, t: float) -> Place:
	var off := q.goes      # he has just been relieved
	q.goes = false
	if off or g.stalls.is_empty() or g.wet or not "sell" in q.can or g.hour < OPEN[0] or g.hour > OPEN[1] - 0.2: return null
	for T in g.stalls:
		if T.keeper == null and T.relief == null: return _keep(g, q, T, "sell")
	if t - (q.done.get("sell", -9.0) - g.day * 24.0) < 1.6: return null
	for T in g.stalls: if T.keeper and T.relief == null and g.hour - T.since > TURN and T.keeper.act == "sell": return _keep(g, q, T, "relieve")
	return null

static func _keep(g: Ground, q: One, T: Thing, n: String) -> Place:
	q.stall = T
	var s := _begin(g, q, n)
	if s == null:
		q.stall = null
		return null
	if n == "sell":
		if T.last != q: T.since = g.hour
		T.keeper = q
		T.last = q
	else: T.relief = q
	return s

static func _at_the_stall(g: Ground, q: One) -> void:
	if q.act == "relieve" and q.k == 0: return _takes_over(q)
	if q.place.is_ == "behind" and q.stall.keeper == null:
		q.stall.keeper = q
		q.stall.last = q
		q.stall.since = g.hour
	if q.place.is_ != "stool" or q.does: return
	for p: Array in q.plan:      # he does not go home to eat
		if p[1] == "meal" and p[2] != g.day and clock(g, q) >= p[0]:
			p[2] = g.day
			q.does = "eat_bowl"
			q.stay = rnd.randf_range(45.0, 60.0)
			return
	q.does = "" if q.tags.has("child") else "spin" if q.tags.has("woman") else "whittle"

## He is at the stall he takes over: a word, and the other goes.
static func _takes_over(q: One) -> void:
	var o := q.stall.keeper
	if o == null: return
	o.goes = true
	if o.here and o.mate == null and o.to == null and o.called == null:
		_pair(q, o)
		o.now = q.stay
	else: o.now = 0.2

static func _lets_go(q: One) -> void:
	if q.stall == null: return
	if q.stall.keeper == q: q.stall.keeper = null
	if q.stall.relief == q: q.stall.relief = null
	q.stall = null

static func _in_season(g: Ground, r: Dictionary) -> bool: return not r.has("when") or g.season in r.when

const DRAWS := 3.0                ## how much more gladly one goes where the middle is, the fewer are there; four times that when there is nobody at all, or one

## How gladly he does it now.
static func _weight(g: Ground, q: One, n: String, t: float, called := false) -> float:
	var r: Dictionary = Acts.row(n)
	var market := fair(g)
	var w: float = r.get("wet", 0.0) if g.wet else r.get("eve", 0.0) if t > 18.7 else r.fair if market and r.has("fair") else r.w
	if market and not r.has("fair") and not r.has("game") and n != "word" and _midmost(g, r) < NEAR_IT: w *= 0.3
	if w <= 0.0 or not _in_season(g, r): return 0.0
	var h: Array = r.wet_h if g.wet and r.has("wet_h") else r.h
	if t < h[0] or t > h[1]: return 0.0
	if n == q.last and not r.get("twice"): return 0.0
	if q.done.has(n) and g.day * 24.0 + g.hour - q.done[n] < r.get("again", 3.0): return 0.0
	if r.has("day") and q.times.get(n, [-1, 0])[0] == g.day and q.times[n][1] >= r.day: return 0.0
	if r.has("own") and Acts.among(q.tags, r.own): w *= 3.0
	if r.has("best") and t >= r.best[0] and t <= r.best[1]: w *= 3.0
	if n in q.recent and not r.get("twice"): w *= 0.35
	if n in ["wares", "deliver"]: w *= clampf(g.stalls.size() / 3.0, 1.0, 5.0)      # where there is a market, folk come for it
	if g.want > 0.0: w *= 1.0 + DRAWS * (4.0 if g.want > 0.75 else g.want) * _midmost(g, r)
	if called: return w
	if (r.has("needs") or r.has("hearers")) and _them(g, q, r) == Vector2.INF: return 0.0
	if r.has("with") and g.who.any(func(o: One) -> bool: return o != q and o.act == n): w *= 2.0
	return w

## He sets out on it, if there is room for him at every place it needs and nobody near is at the same.
static func _begin(g: Ground, q: One, n: String) -> Place:
	var r: Dictionary = Acts.row(n)
	if r.has("game"): return _game(g, q, n, r)
	q.them = _them(g, q, r)
	var L := _lay(g, q, r.steps)
	q.them = Vector2.INF
	if L.is_empty(): return null
	for i in L.size(): if r.steps[i].has("two") and (L[i] == null or _free_for(g, q, n, Vector2(L[i].x, L[i].z)) == null): return null
	var main := _main(r.steps, L)
	var many := 0
	for o in g.who:
		if o == q or o.act != n and Acts.row(o.act).get("key", o.act) != r.get("key", n): continue
		var p := _main(o.steps, o.at)
		if p and Vector2(p.x, p.z).distance_to(Vector2(main.x, main.z)) < Acts.ALIKE: many += 1
	var room := int(r.get("with", 1))
	if r.get("key", n) == "wares": room = g.stalls.size() if n == "market" else maxi(1, (g.stalls.size() + 1) / 2)      # (as many buyers as there are goods to look at)
	if many >= room: return null
	q.act = n
	q.row = r
	q.steps = r.steps
	q.at = L
	q.k = -1
	q.here = false
	q.waited = 0.0
	for i in L.size(): if L[i] and not r.steps[i].to in NOT_YET and not r.steps[i].has("later"): L[i].by = q
	var c: Array = q.times.get(n, [-1, 0])
	q.times[n] = [g.day, c[1] + 1 if c[0] == g.day else 1]
	var s := _go_on(g, q)
	if s == null:
		end(g, q)
		return null
	if s.one: s.one.called = q
	if _by_two(q): _calls(g, q, r.steps[q.k])
	return s

## Where he finds those his errand cannot be without: somebody who does what it `needs` (one listens where a tale is told), or as many as it wants for `hearers` sitting together (none tells one to an empty shore). INF where there are none.
static func _them(g: Ground, q: One, r: Dictionary) -> Vector2:
	var best := Vector2.INF
	if not r.has("needs") and not r.has("hearers"): return best
	for o in g.who:
		if o == q or not o.here: continue
		if r.has("needs"):
			if not o.does in r.needs: continue
		else:
			if not o.sits or asleep(g, o): continue
			if g.who.filter(func(w: One) -> bool: return w != q and w.here and w.sits and absf(w.x - o.x) < THEM and absf(w.z - o.z) < THEM).size() < r.hearers: continue
		var at := Vector2(o.x, o.z)
		if at.distance_to(Vector2(q.x, q.z)) < FAR and (best == Vector2.INF or at.distance_to(Vector2(q.x, q.z)) < best.distance_to(Vector2(q.x, q.z))): best = at
	return best
const THEM := 6.0

## Two of an age who play. One runs to where the other is (who stays till he comes, whatever he is at); then _play.
static func _game(g: Ground, q: One, n: String, r: Dictionary) -> Place:
	var o: One = null
	for w in g.who:
		if w == q: continue
		if w.act == n and absf(w.x - q.x) < Acts.ALIKE and absf(w.z - q.z) < Acts.ALIKE: return null
		if not n in w.can or not w.here or w.mate or w.called or w.to or asleep(g, w) or w.act in Acts.KEEPS or Vector2(w.x, w.z).distance_to(Vector2(q.x, q.z)) > 95.0: continue
		if o == null or absf(w.x - q.x) + absf(w.z - q.z) < absf(o.x - q.x) + absf(o.z - q.z): o = w
	var p := _beside(g, q, [o], 99.0) if o else null
	if p == null: return null
	p.with_ = null
	p.one = o
	q.act = n
	q.row = r
	q.steps = [{"to": "game", "do": "", "t": [4.0, 4.0], "run": true}]
	q.at = [p]
	q.k = -1
	q.here = false
	q.waited = 0.0
	o.called = q
	var c: Array = q.times.get(n, [-1, 0])
	q.times[n] = [g.day, c[1] + 1 if c[0] == g.day else 1]
	return _go_on(g, q)

## They have met: the same way for both, from turn to turn over open ground, with a place of his own for each beside the other's.
static func _play(g: Ground, q: One, o: One) -> void:
	var n := q.act
	var r := q.row
	var way: Array = [[q.place, _new("game", Vector2(o.x, o.z), o.yaw)]]
	var from := Vector2(q.x, q.z)
	for i in rnd.randi_range(r.game[0], r.game[1]):
		var two := _side_by_side(g, from, way, 19.0, 7.0)
		if two.is_empty(): break
		way.append(two)
		from = Vector2(two[0].x, two[0].z)
	if way.size() < 4:      # no room to run: they talk
		_pair(q, o)
		q.stay = 9.0
		return
	end(g, o)
	for i in 2:
		var w: One = [q, o][i]
		w.act = n
		w.row = r
		w.steps = range(way.size()).map(func(_k: int) -> Dictionary: return {"to": "game", "do": "", "t": [14.0, 14.0], "run": true})
		w.at = way.map(func(two: Array) -> Place: return two[i])
		w.k = 0
		w.place = w.at[0]
		w.place.by = w
		w.here = true
		w.side = i
		w.fellow = [o, q][i]
	_turn(q)

## Two places a pace apart, on open ground so far from there, and not near a turn they have made already.
static func _side_by_side(g: Ground, from: Vector2, way: Array, r: float, least: float) -> Array:
	var L: Array = g.has.get("stroll", []).filter(func(p: Place) -> bool:
		var d := from.distance_to(Vector2(p.x, p.z))
		return d >= least and d <= r and p.open and not way.any(func(two: Array) -> bool: return absf(two[0].x - p.x) < 5.0 and absf(two[0].z - p.z) < 5.0))
	for i in 5:
		if L.is_empty(): return []
		var u := rnd.randi() % L.size()
		for _i in 2:      # rather on the green
			var w := rnd.randi() % L.size()
			if L[w].pull > L[u].pull: u = w
		var p: Place = L.pop_at(u)
		var at := Vector2(p.x, p.z)
		var a := rnd.randf() * TAU
		for j in 8:
			var b := at + Vector2.from_angle(a + j * PI / 4.0) * 1.15
			if g.net and (not g.net.is_free(b.x, b.y) or not g.net.clear(at, b, true)): continue
			if g.who.any(func(w: One) -> bool: return not w.tags.has("child") and w.at.any(func(o: Place) -> bool: return o != null and (absf(o.x - at.x) < 0.8 and absf(o.z - at.y) < 0.8 or absf(o.x - b.x) < 0.8 and absf(o.z - b.y) < 0.8))): continue
			return [_new("game", at, atan2(b.x - at.x, b.y - at.y)), _new("game", b, atan2(at.x - b.x, at.y - b.y))]
	return []

static func _new(k: String, at: Vector2, yaw: float) -> Place:
	var s := Place.new()
	s.is_ = k
	s.x = at.x
	s.z = at.y
	s.yaw = yaw
	return s

## The place of the step that takes longest: it is by that one sees what he is about.
static func _main(steps: Array, L: Array) -> Place:
	var best: Place = null
	var m := -1.0
	for i in mini(steps.size(), L.size()):
		if L[i] and steps[i].t[1] > m:
			m = steps[i].t[1]
			best = L[i]
	return best

## A place for every step, or nothing if one is lacking.
static func _lay(g: Ground, q: One, steps: Array) -> Array:
	var o: Array = []
	for i in steps.size():
		var s: Dictionary = steps[i]
		var p: Place = null
		if s.has("unless") and o[s.unless] != null: p = null
		elif s.has("later"):
			for b: Place in q.stall.kin if q.stall else []: if b.is_ == s.to: p = b
		elif s.has("same_as"): p = o[s.same_as]
		elif s.to == "one": p = _to_somebody(g, q, s.get("wakes", false))
		elif s.to == "mine": p = q.mine
		else: p = _find(g, q, s, _by_what(q, s, o), o)
		if p == null and not s.get("maybe"): return []
		o.append(p)
	return o

## From where the way to a step is measured.
static func _by_what(q: One, s: Dictionary, L: Array = []) -> Vector2:
	if q.them != Vector2.INF and L.is_empty(): return q.them
	var by: String = s.get("by", "last")
	if by == "home" and q.home: return Vector2(q.home.x, q.home.z)
	if by == "last" and L.size():
		for i in range(L.size() - 1, -1, -1): if L[i]: return Vector2(L[i].x, L[i].z)
	return Vector2(q.x, q.z)

static func _find(g: Ground, q: One, s: Dictionary, from: Vector2, before: Array) -> Place:
	if s.to in BESIDE: return _beside(g, q, q.kin if s.to == "kin" else g.who.filter(func(o: One) -> bool: return o != q and o.here and o.does in Acts.SEEN and o.stay > 12.0 and not o.tags.has("child")), s.get("r", FAR))
	var not_there: Array = []
	for i in 5:
		var p := _nearest(g, q, s, from, before, not_there)
		if p == null or not g.who.any(func(o: One) -> bool: return o != q and _in_his_way(o, p)): return p
		not_there.append(p)      # somebody stands so near it for a talk
	return null

## Whether a place is where he stands beside somebody, or where he will run by at play: these are nowhere in the ground's own list.
static func _in_his_way(o: One, p: Place) -> bool:
	if o.fellow: return o.at.any(func(b: Place) -> bool: return absf(b.x - p.x) < 0.8 and absf(b.z - p.z) < 0.8)
	return o.place != null and o.place.is_ in ["one", "beside", "game"] and absf(o.place.x - p.x) < 0.75 and absf(o.place.z - p.z) < 0.75

static func _nearest(g: Ground, q: One, s: Dictionary, from: Vector2, before: Array, not_there: Array) -> Place:
	var best: Place = null
	var m := INF
	var r: float = s.get("r", FAR) if q.them == Vector2.INF or before.size() else THEM + 1.0
	var to_him := g.him != Vector2.INF and g.aim > 0 and not _seen(g, q)      # nobody is seen to turn his way for him
	var kinds: Array = [s.to]
	if s.has("or"): kinds = kinds + s["or"] if s["or"] is Array else [s.to, s["or"]]
	for kind: String in kinds:
		for p: Place in g.has.get(kind, []):
			var d := absf(p.x - from.x) + absf(p.z - from.y)
			if d > r * 1.4: continue
			d = from.distance_to(Vector2(p.x, p.z))
			if d > r or d < s.get("least", 0.0): continue
			d = (d + 4.0) * rnd.randf_range(0.5, 1.5)
			if g.want > 0.0 and p.pull > 0.0: d *= 1.0 - 0.75 * g.want * p.pull
			if to_him:
				var off := g.him.distance_to(Vector2(p.x, p.z))
				if off > 5.0: d *= lerpf(0.65, 1.0, smoothstep(8.0, 45.0, off))
			if q.stall and s.to in ["behind", "stool", "wares"] and p.thing != q.stall: continue
			if s.get("do") == "chat" and g.who.any(func(o: One) -> bool: return o != q and (o.act == q.act or _of_one(o, p)) and o.here and o.mate == null and absf(o.x - p.x) < 1.6 and absf(o.z - p.z) < 1.6): d *= 0.2      # where one stands alone already
			if d >= m: continue
			if s.get("own"):
				if not same(p.home, q.home): continue
			elif p.home != null and not p.shared and not same(p.home, q.home): continue
			if s.get("open") and not p.open or s.get("roof") and p.open or g.wet and p.sit and p.open: continue
			if s.has("full") and (p.thing == null or p.thing.full != s.full): continue
			if s.get("other") and before.any(func(b: Place) -> bool: return b != null and (b == p or b.thing != null and b.thing == p.thing)): continue
			if _taken(g, q, p) or p in not_there: continue
			m = d
			best = p
		if best: break
	return best

const BESIDE := ["kin", "work"]      ## a place beside somebody, wherever he is or is going: his kin, or one whose work is worth looking at. Found when he comes to that step

static func _beside(g: Ground, q: One, L: Array, r: float) -> Place:
	for o: One in L:
		var p := o.place
		if p == null or p.bed != null or asleep(g, o) or Vector2(p.x, p.z).distance_to(Vector2(q.x, q.z)) > r: continue
		var at := Vector2(p.x, p.z)
		var turn := rnd.randf_range(-0.3, 0.3)
		for i in 9:
			var a: float = p.yaw + [1.9, -1.9, 1.3, -1.3, 2.5, -2.5, 0.8, -0.8, PI][i] + turn
			var b := at + Vector2(sin(a), cos(a)) * (1.7 if i % 3 else 1.45)
			if g.net and (not g.net.is_free(b.x, b.y) or p.from == Vector2.INF and not p.sit and not g.net.clear(at, b, true)): continue
			if g.who.any(func(w: One) -> bool: return w != q and (absf(w.x - b.x) < 0.7 and absf(w.z - b.y) < 0.7 or w.at.any(func(e: Place) -> bool: return e != null and absf(e.x - b.x) < 0.8 and absf(e.z - b.y) < 0.8))): continue
			if _at_a_stall(g, b): continue      # not where he sells
			var s := _new("beside", b, atan2(at.x - b.x, at.y - b.y))
			s.with_ = p
			return s
	return null

static func same(a: Variant, b: Variant) -> bool: return a != null and b != null and a.x == b.x and a.z == b.z

## Somebody has it, or so many are at the thing already, or somebody stands too near it, or the hero does.
static func _taken(g: Ground, q: One, p: Place) -> bool:
	if p.by != null and p.by != q: return true
	if g.him != Vector2.INF and absf(g.him.x - p.x) < 1.6 and absf(g.him.y - p.z) < 1.6: return true
	for o: Place in p.near: if o.by != null and o.by != q: return true
	if p.thing:
		var n := 0
		for o: Place in p.thing.kin: if o.by != null and o.by != q: n += 1
		if n >= p.thing.most: return true
	return false

## A place beside somebody who has a moment: before him if he stands or sits, at his side if his hands are at something.
static func _to_somebody(g: Ground, q: One, wakes := false) -> Place:
	var L: Array[One] = []
	var from := Vector2(q.x, q.z)
	for o in g.who:
		if o == q or not o.here or o.mate or o.called or o.to or o.place == null or o.place.bed != null or o.k < 0 or o.steps[o.k].get("talk", true) == false or o.act == "word" or o.tags.has("child") != q.tags.has("child"): continue
		if g.wet and o.place.open: continue      # nobody stands talking in the rain, but under a roof
		if o.act in ["meal", "supper", "home", "indoors"] or Vector2(o.x, o.z).distance_to(from) > 32.0: continue
		if o.stay < 9.0 and not wakes or wakes != (o.does == "doze"): continue
		L.append(o)
	while L.size():
		var o: One = L[rnd.randi() % L.size()]
		L.erase(o)
		var at := Vector2(o.x, o.z)
		for off: float in ([1.75, -1.75, 2.2, -2.2, 1.3, -1.3] if o.does and not o.sits else [0.25, -0.3, 0.7, -0.8, 1.2, -1.3]):
			var a := o.yaw + off
			var p := at + Vector2(sin(a), cos(a)) * (0.62 if wakes else 1.35 if not o.sits else 1.5)
			if g.net and (not g.net.is_free(p.x, p.y) or not o.place.sit and not g.net.clear(at, p, true)): continue
			if _at_a_stall(g, p): continue      # not where he sells, nor where one buys
			if g.who.any(func(w: One) -> bool: return w != q and w.here and w != o and Vector2(w.x, w.z).distance_to(p) < 0.8 or w != q and w != o and w.at.any(func(b: Place) -> bool: return b != null and absf(b.x - p.x) < 0.8 and absf(b.z - p.y) < 0.8)): continue
			var s := Place.new()
			s.x = p.x
			s.z = p.y
			s.yaw = atan2(at.x - p.x, at.y - p.y)
			s.is_ = "one"
			s.open = o.place.open
			s.one = o
			return s
	return null

static func _at_a_stall(g: Ground, p: Vector2) -> bool:
	return g.stalls.any(func(T: Thing) -> bool: return absf(T.at.x - p.x) < 3.0 and absf(T.at.y - p.y) < 3.0 and T.kin.any(func(b: Place) -> bool: return absf(b.x - p.x) < 0.7 and absf(b.z - p.y) < 0.7))

## Nothing for him just now: a few steps, and a look about. Never for long.
static func _stroll(g: Ground, q: One) -> Place:
	if g.wet:      # nor strolls in it: in by a fire, or under the eaves
		for n: String in ["indoors", "eaves"]:
			var in_ := _begin(g, q, n)
			if in_: return in_
	var s := {"to": "stroll", "or": ["hearth", "view", "eaves"], "do": "", "t": [3.0, EMPTY - 1.0], "r": 40.0, "least": 5.0}
	var p := _find(g, q, s, Vector2(q.x, q.z), [])
	if p == null:      # every place about him is taken
		s.r = 140.0
		p = _find(g, q, s, Vector2(q.x, q.z), [])
	if p == null: p = _new("stroll", Vector2(q.x, q.z), q.yaw)      # and there as well: he stands a moment where he is
	q.act = "stroll"
	q.row = {"w": 1.0, "wet": 1.0}
	q.steps = [s]
	q.at = [p]
	q.k = 0
	return _sends(q, s, p)

# ---------------------------------------------------------------- the ground

## Which places are so close that two could not both be used: worked out once, for a ground laid out anew.
static func neighbours(g: Ground, r := 0.75) -> void:
	var C := {}
	var all := {}
	for k: String in g.has: for p: Place in g.has[k]: all[p] = true
	for p: Place in all:
		p.near = []
		var at := Vector2i(floori(p.x / 2.0), floori(p.z / 2.0))
		for i in [-1, 0, 1]:
			for j in [-1, 0, 1]:
				for o: Place in C.get(at + Vector2i(i, j), []):
					if absf(o.x - p.x) > r or absf(o.z - p.z) > r or o.thing != null and o.thing == p.thing and p.sit: continue
					o.near.append(p)
					p.near.append(o)
		C.get_or_add(at, []).append(p)
	g.central = {}
	g.stalls = []
	for k: String in g.has:
		for p: Place in g.has[k]:
			p.pull = 0.0 if g.mid == Vector2.INF or not p.open and not p.shared else 1.0 - smoothstep(9.0, 30.0, g.mid.distance_to(Vector2(p.x, p.z)))
			g.central[k] = maxf(g.central.get(k, 0.0), p.pull)
			if k == "behind" and p.thing and not p.thing in g.stalls: g.stalls.append(p.thing)
