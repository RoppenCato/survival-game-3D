extends Bot
## Quests tracked (Robin, 2026-12-29): the log's button, the words at the side of the screen, the ground on both maps, and one mark for a whole village.
##   T=100 sh tools/run.sh bot=track most=80 out=C:/folder [pic=1]

func play() -> void:
	Play.trial = true
	if Waters.at_home(): Play.chapter_one()      # with water=south or north: only=areas
	await step(5)
	await idle(8.0)
	Play.S.day.t = 11.0
	for part in str(main.args.get("only", "areas,taken,log,side,map,mini,saved")).split(","): await call("try_" + part)

func _take(L: Array) -> void: for q: Array in L: Tasks._take(q[0], q[1])

## Some time of play, and then what is on the glass is drawn.
func _drawn(s := 0.3) -> void:
	await secs(s)
	for i in 3: await get_tree().process_frame

## Every small quest there is: where it leads, and that it is somewhere a man can go.
func try_areas() -> void:
	var none := []
	for id: String in Tasks._ids():
		var q := Tasks.text(id)
		if q.water != Waters.now: continue
		var L: Array = Tasks._fit(id)
		var who: String = L[0][0] if L else ""
		Play.S.quests["task." + id] = {"s": "open", "shown": [], "day": 1, "who": who, "at": Tasks._from(id), "seen": 0}
		var A := Whither.areas("task." + id)
		var words := "; ".join(A.map(func(a: Dictionary) -> String: return "%.0f,%.0f r %.0f%s" % [a.x, a.z, a.r, "" if a.known else " unseen"]))
		if A.is_empty(): none.append("%s (%s %s)" % [id, q.kind, q.get("what", "")])
		else: say("   %s, %s %s, by %s: %s" % [id, q.kind, q.get("what", ""), who, words])
		want(A.size() <= Tasks.parts(id).size() and A.all(func(a: Dictionary) -> bool: return a.r > 5.0 and a.r < 160.0 and absf(a.x) < 2000.0 and absf(a.z) < 2000.0), "%s: %d" % [id, A.size()]) if A else null
		if who:      # done: whoever asked
			for p: Dictionary in Tasks.parts(id): if q.kind == "bring": Play.give(p.what, p.n, true)
			for p: Dictionary in Tasks.parts(id): if q.kind != "bring": for i in p.n: Play.did(Tasks._deed(q))
			Whither._kept.clear()
			if Tasks.ready(id):
				var B := Whither.areas("task." + id)
				want(B.size() == 1 and B[0].ready, "%s done: back to %s, %s" % [id, who, B])
			Play.S.slots.fill(null)
		Play.S.quests.erase("task." + id)
		Whither._kept.clear()
	say("   with no ground of their own: %s" % ", ".join(none))

const FIVE := [["boars3", "Gorm"], ["fish5", "Gamli"], ["boars0", "Arnor"], ["deer2", "Gorm"], ["mushrooms4", "Gorm"]]

func _five() -> void:
	Play.S.track = []
	Play.S.did["seen:brynjasmark"] = 1
	for q: Array in FIVE:
		Play.S.quests.erase("task." + q[0])      # begun anew, whatever a part before this one did with it
		Tasks._take(q[0], q[1])
	Play.S.track = []                      # let go of them all: each part tracks what it needs
	Play.S.follow = ""
	Whither._kept.clear()
	UI.quest_news.clear()

## "The latest quest you pick up should become active" (Robin, the night of 2026-12-29): in front by itself, the oldest gives way to a sixth, and what he has let go of stays let go.
func try_taken() -> void:
	for id: String in Tasks.open_ids(): Quests.give_up("task." + id)
	Play.S.track = []
	Tasks._take("boars3", "Gorm")
	want(Quests.tracked() == ["task.boars3"] and Quests.followed() == "task.boars3", "taken on, and tracked by itself: %s" % [Quests.tracked()])
	Tasks._take("fish5", "Gamli")
	want(Quests.tracked() == ["task.fish5", "task.boars3"] and Quests.followed() == "task.fish5", "the next one stands before it: %s" % [Quests.tracked()])
	Quests.track("task.fish5", false)
	Quests.look()
	Play.did("killed:boar")
	want(Quests.tracked() == ["task.boars3"] and Quests.followed() == "task.boars3", "let go of, it stays so: %s" % [Quests.tracked()])
	for q: Array in [["boars0", "Arnor"], ["deer2", "Gorm"], ["mushrooms4", "Gorm"], ["stew1", "Gorm"]]: Tasks._take(q[0], q[1])
	want(Quests.tracked() == ["task.stew1", "task.mushrooms4", "task.deer2", "task.boars0", "task.boars3"], "five: %s" % [Quests.tracked()])
	Play.S.quests.erase("quest.saltvik")
	var opens: Variant = Quests._quest("quest.saltvik").opens
	Quests._passed(opens)
	for n: String in Quests._quest("quest.saltvik").needs: Play.S.quests[n] = {"s": "done", "shown": [], "day": 1}
	Play.S.quests["quest.aslak.boat"] = {"s": "done", "shown": [], "day": 1}      # it comes first
	for n: String in ["quest.sail-east", "task.fish5", "task.boars0", "task.mushrooms4", "task.stew1"]: Play.S.quests[n].s = "done"      # five at once only an old save has: there is room for one of the story's when two are left
	Quests.look()
	if Quests._state("quest.saltvik") == "open": want(Quests.tracked() == ["quest.saltvik", "task.deer2", "task.boars3"], "one of the story's, in front: %s" % [Quests.tracked()])
	else: want(false, "the story's quest did not open: %d open, %s, needs %s %s" % [QuestTree.open_count(), Quests.open_list().map(func(q): return q.id), Quests._quest("quest.saltvik").needs, Quests.met(opens)])
	await _drawn(0.5)
	if main.args.has("pic"): await pic("track_taken")
	# as the game is saved and opened: what he had let go of is not tracked again
	Play.S.track = ["task.deer2"]
	Quests.look()
	Quests.look()
	want(Quests.tracked() == ["task.deer2"], "opened again as he left it: %s" % [Quests.tracked()])
	Play.S.quests["quest.saltvik"] = {"s": "done", "shown": [], "day": 1}
	UI.quest_news.clear()

## The button, Shift and a press on the line, no more than five, and what is done or let go is tracked no more.
func try_log() -> void:
	_five()
	want(Quests.tracked().is_empty(), "he has let go of them all")
	UI.open("book", "quests")
	await secs(0.4)
	var b = UI.it.panels.book
	await press_on(Tasks.text("boars3").title)
	want(b._track.visible and b._track.text == "Track", "the log offers to track it")
	await press_on("Track")
	want(Quests.tracked() == ["task.boars3"] and b._track.text == "Untrack", "tracked: %s" % [Quests.tracked()])
	if main.args.has("pic"): await pic("track_log")
	var over := false
	for q in [b._hint, b._track, b._follow, b._drop]: for r in [b._hint, b._track, b._follow, b._drop]: over = over or q != r and q.visible and r.visible and q.get_rect().intersects(r.get_rect())
	want(not over, "the four buttons are clear of each other")
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.shift_pressed = true
	e.position = _find(get_tree().root, Tasks.text("fish5").title).get_global_rect().get_center()
	e.global_position = e.position
	get_viewport().push_input(e, true)
	e = e.duplicate()
	e.pressed = false
	get_viewport().push_input(e, true)
	await _drawn()
	want(Quests.tracked().size() == 2, "Shift and a press: %s" % [Quests.tracked()])
	await press_on(Tasks.text("boars3").title)
	await press_on("Untrack")
	want(Quests.tracked() == ["task.fish5"], "and let go: %s" % [Quests.tracked()])
	for q: Array in FIVE: Quests.track("task." + q[0])
	want(Quests.tracked().size() == 5, "five at once")
	var main_one := "quest.saltvik"
	Play.S.quests[main_one] = {"s": "open", "shown": [0], "day": 1}
	var oldest: String = Quests.tracked()[-1]
	Quests.track(main_one)
	want(Quests.tracked().size() == 5 and Quests.tracked()[0] == main_one and not Quests.tracked().has(oldest), "a sixth, and the oldest gives way: %s" % [Quests.tracked()])
	var one: String = Quests.tracked()[2]
	Quests.give_up(one)
	want(Quests.tracked().size() == 4 and not Quests.tracked().has(one), "one given up is tracked no more: %s" % [Quests.tracked()])
	UI.shut(true)
	await secs(0.3)

## The words at the side: they count, light up, and say whom to go to.
func try_side() -> void:
	_five()
	for id in ["boars3", "mushrooms4", "fish5"]: Quests.track("task." + id)
	await _drawn()
	var hud: Hud = UI.it.hud if "hud" in UI.it else main.hud
	want(hud.tracker.visible and UiTracker.high > UiTracker.TOP + 60.0, "at the side of the screen, down to %.0f" % UiTracker.high)
	want(UiTracker.lines("task.boars3") == [[UiLog.page("task.boars3").goals[0].t, "0/3", false]], "%s" % [UiTracker.lines("task.boars3")])
	Play.did("killed:boar")
	await _drawn(0.2)
	want(UiTracker.lines("task.boars3")[0][1] == "1/3" and UiTracker.lit(), "one more, and the line lights up")
	if main.args.has("pic"): await pic("track_side")
	Play.did("killed:boar")
	Play.did("killed:boar")
	await _drawn(0.2)
	want(UiTracker.lines("task.boars3")[0][0] == "Go and tell Gorm", "done: %s" % [UiTracker.lines("task.boars3")])
	if main.args.has("pic"): await pic("track_ready")
	UI.open("bag")
	await secs(0.3)
	want(not hud.tracker.is_visible_in_tree() or not hud.tracker.visible, "not beside an open board")
	UI.shut(true)
	await secs(0.3)

func _hits(w: String) -> Array: return UiSigns.hits.filter(func(q: Array) -> bool: return str(q[1]).contains(w))

## The big map: a village has one mark for all who ask, near to each has their own; the ground tells what it is.
func try_map() -> void:
	_five()
	Quests.track("task.boars3")
	Quests.track("task.mushrooms4")
	Play.S.quests["quest.arnor.house"] = {"s": "done", "shown": [], "day": 1}
	UiChart.see_all()
	UI.open("map")
	await _drawn(0.6)
	var m = UI.it.panels.map
	var ask := UiChart.asking()
	say("   who asks: %s" % [ask.map(func(q: Dictionary) -> String: return "%s%s of %d at %.0f, %.0f" % [q.w, q.who, q.v, q.x, q.z])])
	var villages := {}
	for q: Dictionary in ask: villages["%s%d" % [q.w, q.v] if q.v >= 0 else q.who] = 1
	m.zoom = 1.0
	m._want = 1.0
	await _drawn()
	var far := _hits("something to ask") + _hits("waits to hear")
	want(far.size() <= villages.size(), "far off: %d marks for %d who ask in %d places" % [far.size(), ask.size(), villages.size()])
	if main.args.has("pic"): await pic("track_map_far")
	for v: Dictionary in Village.places:
		var there := ask.filter(func(q: Dictionary) -> bool: return q.v == int(v.i))
		if there.size() < 2: continue
		m.mid = Vector2(v.x, v.z)
		m.zoom = 4.0
		m._want = 4.0
		await _drawn()
		var near_ := _hits("something to ask") + _hits("waits to hear")
		want(near_.size() > 1 or there.all(func(q: Dictionary) -> bool: return Vector2(q.x - there[0].x, q.z - there[0].z).length() < 7.0), "near to %s: %d marks for %d; %s" % [v.name, near_.size(), there.size(), near_])
		if main.args.has("pic"): await pic("track_map_near")
		break
	var g: Dictionary = Whither.areas("task.boars3")[0]
	m.mid = Vector2(g.x, g.z)
	m.zoom = 2.0
	m._want = 2.0
	await _drawn()
	var at: Vector2 = m.paper.spot(Vector2(g.x, g.z + g.r * 0.7)) + m.paper.position
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	get_viewport().push_input(e, true)
	UI.at = at
	await _drawn(0.5)
	want(m._over_it.has("task.boars3"), "the pointer on the boars' ground: %s" % [m._over_it])
	if main.args.has("pic"): await pic("track_map_over")
	UI.shut(true)
	await secs(0.3)

## The small map: nobody's ! or ?, and only the ground of what is tracked.
func try_mini() -> void:
	_five()
	await _drawn()
	var mini: UiMini = (UI.it.hud if "hud" in UI.it else main.hud).mini
	want(mini._grounds.is_empty(), "nothing tracked, nothing on the small map")
	Quests.track("task.boars3")
	Quests.track("task.boars0")
	Quests.track("quest.sail-east")
	await _drawn()
	say("   on it: %s" % [mini._grounds.map(func(q: Dictionary) -> String: return "%d %s" % [q.n, "in" if q.inside else "at the rim"])])
	want(not mini._grounds.is_empty() and mini._grounds.all(func(q: Dictionary) -> bool: return q.n <= 3), "two tracked: %d" % mini._grounds.size())
	Quests.track("task.boars3", false)
	for id in ["mushrooms4", "deer2", "boars3"]: Quests.track("task." + id)
	await _drawn()
	var rim := mini._beyond()
	for i in rim.size(): for j in i: want(rim[i].at.distance_to(rim[j].at) > 0.22, "on the rim %d and %d stand clear of each other: %.2f" % [rim[j].n, rim[i].n, rim[i].at.distance_to(rim[j].at)])
	if main.args.has("pic"): await pic("track_mini")
	# at the ground itself
	var g: Dictionary = Whither.areas("task.boars3")[0]
	UiChart.see_all()
	await tp(g.x, g.z)
	await _drawn(1.0)
	want(mini._grounds.any(func(q: Dictionary) -> bool: return q.n == 1 and q.inside) and not mini._beyond().any(func(q: Dictionary) -> bool: return q.n == 1), "on the ground itself it is drawn there, and not on the rim")
	if main.args.has("pic"): await pic("track_there")

## In the save, and an old save without it.
func try_saved() -> void:
	_five()
	Quests.track("task.boars3")
	var row: Dictionary = JSON.parse_string(JSON.stringify(Play.S))
	want(row.track == ["task.boars3"], "kept: %s" % [row.track])
	Play.S.erase("track")
	want(Quests.tracked().is_empty(), "a save from before: none")
	Play.S.track = []
