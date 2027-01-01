extends "res://tests/world.gd"
## Many days of a village's people one after another: what each is about and when, whether it comes to its end, whether two do the same within sight, who stands idle with nothing in his hands, and who walks through what,
## with the way he was on (bot=world walks one day):
##   LIGHT=1 GODOT="--headless --fixed-fps 60" sh tools/run.sh bot=folk_days days=6 [only=Saltvik] [water=south] [who=Gorm: his day, hour by hour] [rain=1: every other day] [kind=rain: always] [season=winter] [words=1: what is said by the place he stands at]
const STUCK := 20.0           ## and who walks without coming a metre on in so many seconds stands against something
const IDLE := 8.0            ## seconds anybody may stand with empty hands
const H := 95.0              ## seconds of an hour by day (play.gd)

var _words := [""]
var _done := {}              ## what is counted of the village at hand

func play() -> void:
	await secs(0.5)
	var all := 0
	var met := 0
	var trail := {}      # his last steps
	if main.args.has("kind"): Sky3.set_kind(main.args.kind)
	if main.args.has("season"): Sky3.set_season(main.args.season, true)
	for v: Folk.Place in Folk._places:
		if v.i >= 50 or main.args.has("only") and not v.p.name in str(main.args.only).replace("_", " ").split(","): continue
		await tp(v.p.focus[0] + 3.0, v.p.focus[1] + 4.0)
		while not v.laid:
			await step(1)
			await get_tree().process_frame
		var seen := {}
		var was := {}      # where each set off from
		_done = {"began": {}, "by": {}, "ends": 0, "short": 0, "idle": {}, "stands": {}, "still": 0.0, "walks": 0.0, "works": 0.0, "sits": 0.0, "talks": 0.0, "alike": {}, "act": {}, "at": {}, "stuck": {}, "cost": 0, "n": 0, "far": 0.0, "log": []}
		for day in int(main.args.get("days", "4")):
			Play.S.day.t = 5.0
			Play.S.day.n = int(Play.S.day.n) + 1
			var n := 0
			while Play.S.day.t < 23.4:
				if main.args.has("rain") and n % 100 == 0: Sky3.now.rain = 0.7 if day % 2 and Play.S.day.t > 9.0 and Play.S.day.t < 13.0 else 0.0
				var at := {}
				for q in v.who: at[q] = [Vector2(q.x, q.z), q.st]
				var from := Time.get_ticks_usec()
				Folk.tick(0.1, h())
				_done.cost += Time.get_ticks_usec() - from
				_done.n += 1
				Play.S.day.t += 0.1 / H
				n += 1
				_count(v, 0.1)
				if Murmurs.who and Murmurs._said != _words[-1]:
					_words.append(Murmurs._said)
					if main.args.has("words"): say("    %05.2f %s (%s, %.0f m)%s: %s" % [Play.S.day.t, Murmurs.who.n, Murmurs.who.e.act if Murmurs.who.e else "-", Murmurs.who.d, " to " + Murmurs._to.n if Murmurs._to else "", Murmurs._said])
				for q: Folk.Soul in v.who:
					if not at.has(q): continue      # he has just come over from another quarter (src/fair.gd)
					if q.st == "walk" and at[q][1] != "walk": was[q] = at[q][0]
					var b := Vector2(q.x, q.z)
					if b.distance_to(at[q][0]) > 0.9: say("!! %s jumped %.1f m at %.2f" % [q.n, b.distance_to(at[q][0]), Play.S.day.t])
					if main.args.has("trail"):
						if not trail.has(q): trail[q] = []
						trail[q].append("%.2f %.2f %s%d%s" % [b.x, b.y, q.st, q.pi, v.who.filter(func(o: Folk.Soul) -> bool: return o != q and Vector2(o.x, o.z).distance_to(b) < 0.8).map(func(o: Folk.Soul) -> String: return " %s %.2f %.2f" % [o.n, o.x, o.z])])
						if trail[q].size() > 40: trail[q].pop_front()
					if n % 5 or at[q][0] == b or not _in_something(q): continue
					met += 1
					var k := "%s %.0f %.0f" % [q.n, q.x, q.z]
					if seen.has(k): continue
					seen[k] = true
					say("%s %s, %s (%s %d) at %.2f, %.2f in %s; %.0f m from him; set off from %s; corner %d of %s" % [v.p.name, q.n, q.st, q.e.act, q.e.k, b.x, b.y, _what, q.d, was.get(q), q.pi, Array(q.path).map(func(p: Vector2) -> String: return "%.1f %.1f" % [p.x, p.y])])
					if main.args.has("trail"): for l: String in trail[q]: print("TRAIL ", l)
			all += 1
		_tell(v, int(main.args.get("days", "4")))
	want(met == 0, "%d days: somebody in something %d half seconds" % [all, met])

func _count(v: Folk.Place, dt: float) -> void:
	for q in v.who:
		var e := q.e
		var was: Array = _done.act.get(q, ["", 0])
		if e.act != was[0]:
			if e.act and e.act != "stroll":
				_done.began[e.act] = _done.began.get(e.act, 0) + 1
				_done.by.get_or_add(q.n, {})[e.act] = _done.by.get(q.n, {}).get(e.act, 0) + 1
			if main.args.get("who", "") == q.n: _done.log.append("%05.2f %s" % [Play.S.day.t, e.act if e.act else "-"])
			_done.act[q] = [e.act, e.k]
		var here := Vector2(q.x, q.z)
		if q.st != "walk" or here.distance_to(_done.at.get(q, [Vector2.INF])[0]) > 1.0: _done.at[q] = [here, 0.0]
		_done.at[q][1] += dt
		if _done.at[q][1] > STUCK and _done.at[q][1] - dt <= STUCK:
			_done.stuck["%s, %s, at %.1f %.1f" % [q.n, e.act, q.x, q.z]] = Play.S.day.t
		if q.post or q.more.has("beat"): continue
		var abed := q.spot != null and q.spot.bed != null and q.st == "stay"
		if abed: continue
		var does := Folk._does(q) != "" or e.act != "" and q.st == "stay" and (e.does in Acts.AS or e.does in Acts.CLIP)
		_done["walks" if q.st == "walk" else "talks" if q.mate else "sits" if q.sits else "works" if does else "still"] += dt
		var idle: bool = q.st == "stay" and not q.sits and not q.eats and not does and q.mate == null and e.called == null and not e.tags.has("keeper") and not e.act in ["chase", "follow", "look_on"] and q.n != AslaksYard.HIS
		_done.stands[q] = _done.stands.get(q, 0.0) + dt if idle else 0.0
		if _done.stands[q] > IDLE and _done.stands[q] - dt <= IDLE: _done.idle["%s, %s" % [q.n, e.act if e.act else "no errand"]] = _done.idle.get("%s, %s" % [q.n, e.act if e.act else "no errand"], 0) + 1
	if _done.n % 50: return
	for i in v.who.size():
		var a: Errand.One = v.who[i].e
		if a.act in ["", "stroll"] or a.act in ["wares", "market"] and v.ground.stalls.size() > 2 or not a.here or int(Acts.ALL[a.act].get("with", 1)) > 1 or a.place != Errand._main(a.steps, a.at): continue
		for j in i:
			var b: Errand.One = v.who[j].e
			if b.fellow == a: continue      # the two of them play together
			if b.act == a.act and b.here and b.place == Errand._main(b.steps, b.at) and Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z)) < Acts.ALIKE:
				var k := "%s: %s and %s" % [a.act, a.n, b.n]
				if not _done.alike.has(k): say("    alike at %.2f: %s at %.1f %.1f since %.0f s, %s at %.1f %.1f" % [Play.S.day.t, a.n, a.place.x, a.place.z, a.stay - a.who.t, b.n, b.place.x, b.place.z])
				_done.alike[k] = _done.alike.get(k, 0) + 1

func _tell(v: Folk.Place, days: int) -> void:
	var L: Array = _done.began.keys()
	L.sort_custom(func(a: String, b: String) -> bool: return _done.began[a] > _done.began[b])
	var all: float = _done.walks + _done.talks + _done.sits + _done.works + _done.still
	var some := 0
	for k: String in L: some += _done.began[k]
	var free := v.who.filter(func(q: Folk.Soul) -> bool: return q.post == null and not q.more.has("beat")).size()
	say("%s, %d of them: %.1f errands each a day; walks %d%%, works %d%%, sits %d%%, talks %d%%, stands %d%%; %.2f ms a frame; %d left out for want of room" % [v.p.name, v.who.size(), float(some) / days / maxi(1, free), 100 * _done.walks / all, 100 * _done.works / all, 100 * _done.sits / all, 100 * _done.talks / all,
		100 * _done.still / all, _done.cost / 1000.0 / _done.n, v.ground.lost])
	say("    a day: " + ", ".join(L.map(func(k: String) -> String: return "%s %.1f" % [k, float(_done.began[k]) / days])))
	say("    places: " + ", ".join(v.ground.has.keys().map(func(k: String) -> String: return "%s %d" % [k, v.ground.has[k].size()])))
	say("    %d lines said within hearing, %d of them different" % [_words.size() - 1, _words.reduce(func(o: Dictionary, w: String) -> Dictionary: return o.merged({w: 1}), {}).size() - 1])
	_words = [""]
	if main.args.has("each"): for q in v.who: say("    %s (%s): %s; hearth seats of his own %d, may %d, post %s" % [q.n, ", ".join(q.e.tags), _done.by.get(q.n), v.home.filter(func(s: Folk.Spot) -> bool: return Errand.same(s.home, q.home)).size(), q.e.can.size(), q.post != null or q.more.has("beat")])
	if _done.log.size(): say("    %s: %s" % [main.args.who, "; ".join(_done.log)])
	want(_done.alike.is_empty(), "%s: no two alike within sight %s" % [v.p.name, _done.alike])
	want(_done.idle.is_empty(), "%s: nobody stands with empty hands over %d s %s" % [v.p.name, IDLE, _done.idle])
	want(_done.stuck.is_empty(), "%s: nobody walks against a thing for %d s %s" % [v.p.name, STUCK, _done.stuck])
