class_name RaidMeter
extends RefCounted
## What a fight in a throng is like for him, measured step by step (raid_bot.gd calls it): how many stand at him, how many one stroke of his bites, how long a man lasts whom he
## fights, how thick they stand, how much he is struck. `line()` says it, `sums()` gives it for tools/raids.py.

const NEAR := 3.2                 ## so near him a man of theirs who has eyes for him holds him

var secs := 0.0                   ## of the time somebody of theirs was that near and awake
var held := 0.0                   ## man-seconds
var many := 0.0                   ## seconds with four or more
var most := 0
var strokes := 0
var bites := 0
var wide := 0                     ## strokes that bit three or more
var lasted: Array[float] = []     ## seconds from his first blow on a man until that man lay there, those he felled himself
var blows: Array[int] = []        ## and how many it took
var from_side := 0                ## parries of a man who was not the one he had struck at last
var chained := 0                  ## and another man, or he, struck within a second after it
var thick := 0.0                  ## the most of all men, both sides, within 3 m of one of them, summed over the time
var _first := {}
var _n := {}
var _when := {}
var _o: Variant = null
var _met := 0
var _parry := 0
var _parry_at := -9.0
var _hits := 0
var _t := 0.0

func step(dt: float) -> void:
	_t += dt
	var h: Hero = Main.it.hero
	var n := 0
	for b: Foe in Beasts.list:
		if b.team or not b.alive or b.wait > 0.0 or b.calm() or not b.K.has("man"): continue
		if b.p.distance_to(h.p) < NEAR and (b.brain == null or b.brain.get("foe") is Hero): n += 1
	if n:
		secs += dt
		held += n * dt
		if n > 3: many += dt
		most = maxi(most, n)
	var c: Dictionary = Fight._cut
	if c.is_empty() or not is_same(c.o, _o):
		if _met:
			bites += _met
			if _met > 2: wide += 1
			strokes += 1
		_met = 0
		_o = null if c.is_empty() else c.o
	if not c.is_empty():
		for i in range(_met, c.met.size()):
			var q: Foe = c.met[i]
			if not _first.has(q): _first[q] = _t
			_n[q] = int(_n.get(q, 0)) + 1
			_when[q] = _t
		_met = c.met.size()
	for q: Variant in _first.keys():
		if is_instance_valid(q) and q.alive: continue
		if is_instance_valid(q) and _t - float(_when[q]) < 0.4:
			lasted.append(_t - float(_first[q]))
			blows.append(int(_n[q]))
		_first.erase(q)
	var s: Dictionary = Fight.stat
	if s.parry > _parry:
		_parry_at = _t
	if s.hits > _hits and _t - _parry_at < 1.0:
		chained += 1
		_parry_at = -9.0
	_parry = s.parry
	_hits = s.hits

static func _mean(L: Array) -> float: return L.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / maxf(1.0, L.size())

func sums() -> Dictionary:
	return {"at_him": snappedf(held / maxf(0.01, secs), 0.01), "crowd": snappedf(many / maxf(0.01, secs), 0.01), "most": most, "bites": snappedf(bites / maxf(1.0, strokes), 0.01), "wide": wide, "strokes": strokes,
		"felled": lasted.size(), "lasts": snappedf(_mean(lasted), 0.1), "blows": snappedf(_mean(blows), 0.1), "parry": Fight.stat.parry, "chained": chained, "near": roundi(secs)}

func line() -> String:
	var q := sums()
	return "at him %.1f men on the average, %d at the most, four or more %.0f %% of %d s; a stroke bites %.2f (%d of %d three or more); a man he fells lasts %.1f s and %.1f blows (%d men); %d parries, %d answered" % [q.at_him, q.most, q.crowd * 100.0, q.near, q.bites, q.wide, q.strokes, q.lasts, q.blows, q.felled, q.parry, q.chained]
