extends "res://tests/bot.gd"
## The book (src/ui/book.gd, pages.gd, ui/lore.gd, ui/plates.gd):   sh tools/run.sh bot=book_test [water=south] [only=pages,links,fog,small,empty,none,feats,pace,look,medals]
## Every page there can be has its words and its picture; it opens where it should; one goes from somebody to his village and back by the keys and the mouse; the places' pictures show only what he has seen, in this water and in
## the others; it fits a small glass; it costs nothing shut and no frame to open. medals: every category of the achievements in an early game and a late one. look: every tongue and many pages in pictures (W=3440 H=1440).

var B: UiBook

func play() -> void:
	if Waters.now == "home": Play.chapter_one()
	await step(5)
	await idle(6.0)
	B = UI.it.panels.book
	for p: String in String(main.args.get("only", "pages,links,fog,small,empty,none,feats")).split(","):
		say("== " + p)
		if UI.is_open(): UI.shut()
		await call("_" + p)

func _forget() -> void:
	for k: String in Play.S.did.keys(): if k.get_slice(":", 0) in ["talk", "spoke", "met", "seen", "landed", "killed", "butchered", "looted", "raided", "gave"]: Play.S.did.erase(k)
	Play.S.held.erase("adze")
	Play.S.fish = {}
	for k: String in Play.S.seen.keys(): if k.begins_with("n_") or k.begins_with("b_"): Play.S.seen.erase(k)

func _meet(o: Variant) -> void:
	if o is String and o.begins_with("held:"): Play.S.held[o.substr(5)] = 1
	elif o is String: Play.S.did[o] = 1
	elif o is Dictionary: for q in o.get("any", o.get("all", [])): _meet(q)
	elif o is Array: for q in o: _meet(q)

func _all() -> void:
	for p: Dictionary in Pages.all():
		_meet(p.opens)
		if p.has("who"): Play.S.did["spoke:" + p.who] = 1
	for k: String in Fishes.ORDER:
		var L: Array = Fishes.KIND[k].cm
		Play.S.fish[k] = {"n": 3 + k.length(), "cm": lerpf(L[0], L[1], 0.55), "at": "Tangholm", "day": 4, "season": "autumn", "hour": 19.6}

func _open(id: Variant = null) -> void:
	UI.open("book", id)
	await _still()

func need(ok: bool, t: String) -> void: if not ok: want(ok, t)      # so many that only what is wrong is told

func _still() -> void:
	await step(3)
	for i in 4: await get_tree().process_frame      # laid out and drawn once: only then does a page ask for its pictures
	await until(func() -> bool: return not UiPlates.busy(), 20.0)
	await secs(0.5)

## Whatever can stand in it: words, a picture, a way to come upon it, and somewhere to be.
func _pages() -> void:
	var L := Pages.all()
	var n := {}
	var ids := {}
	for p: Dictionary in L:
		n[p.tab] = n.get(p.tab, 0) + 1
		need(not ids.has(p.id), "one of each: " + p.id)
		ids[p.id] = 1
		need(p.title != "" and p.under != "" and p.text != "" and p.text.length() < 420, "%s has its words (%d)" % [p.id, p.text.length()])
		need(ResourceLoader.exists(Pages.picture(p)), "%s has its picture" % p.id)
		need(p.of in ([Waters.HOME, "south", "north"] if p.tab != "fish" else Pages.WET.keys()), p.id + " has a water")
		if p.get("at", ""): need(L.any(func(q: Dictionary) -> bool: return q.id == "place." + p.at), "%s lives at a place with a page: %s" % [p.id, p.at])
		if p.tab == "places": need(UiPlates.where(Pages.short(p)).size() == 5 and UiPlates.where(Pages.short(p))[0] == p.of, p.id + " knows where its picture was cut")
	say("   %s" % [n])
	_forget()
	var known := Pages.known()
	want(known.is_empty(), "nothing is known before it is met: %s" % [known.map(func(q: Dictionary) -> String: return q.id)])
	_all()
	want(Pages.known().size() == L.size(), "and all can be: %d of %d %s" % [Pages.known().size(), L.size(), L.filter(func(p: Dictionary) -> bool: return not Pages.known().has(p)).map(func(p: Dictionary) -> String: return p.id)])
	_forget()


## It opens at the newest page when no quest is open; a tongue tells what is unread; E and L shut it.
func _none() -> void:
	for q: Variant in Quests.all(): Play.S.quests[q.id] = {"s": "done", "shown": []}
	B._tab = "quests"
	_forget()
	for k: String in ["talk:arnor:meet", "seen:brynjasmark"]: Play.S.did[k] = 1
	await _open()
	want(B._tab in ["people", "places"], "with no quest open it opens on a page: " + B._tab)
	UI.shut()
	for p: Dictionary in Pages.known(): Play.S.seen["b_" + p.id] = 1
	Play.S.did["met:deer"] = 1
	B._tab = "quests"
	await _open()
	want(B._tab == "beasts" and B._on.beasts == "beast.deer", "and on the newest of them: " + B._on.beasts)
	tap(KEY_L)
	await step(3)
	want(UI.is_open() == "", "L shuts it: " + UI.is_open())

func _links() -> void:
	_forget()
	_all()
	Play.S.seen["b_none"] = 1
	await _open("people")
	want(B._tab == "people" and B._tiles.size() == Pages.known().filter(func(p: Dictionary) -> bool: return p.tab == "people").size(), "people, one tile each: %d" % B._tiles.size())
	want(UiBook.unread("people"), "and unread")
	await press_on("Gamli")
	want(B._on.people == "person.gamli" and Play.S.seen.has("b_person.gamli"), "a press opens his page: " + B._on.people)
	want(B._links.get_child_count() == 1, "with the place he lives at")
	var t: UiTile = B._links.get_child(0)
	await _press(t)
	want(B._tab == "places" and B._on.places == "place.tangholm", "a press goes there: %s %s" % [B._tab, B._on.places])
	await until(func() -> bool: return B._map.visible and B._map.texture != null, 5.0)      # it is read beside the game: with others running that takes a moment
	want(B._map.visible and B._map.texture != null, "its picture is there")
	var back := B._links.get_children().filter(func(q: UiTile) -> bool: return q.page == "person.gamli" or q.id == "gamli")
	want(back.size() == 1, "and those who live there: %d" % B._links.get_child_count())
	if back: await _press(back[0])
	want(B._tab == "people" and B._on.people == "person.gamli", "and back to him")
	# every page once: it must hold its words
	for id: String in ["people", "places", "beasts", "fish"]:
		B._go(id)
		for q: UiTile in B._tiles.duplicate():
			B._look_at(q.page)
			await step(1)
		want(not UiBook.unread(id), id + ": all read")
	UI.shut()

func _press(c: Control) -> void:
	var at := c.get_global_rect().get_center()
	button(MOUSE_BUTTON_LEFT, true, at)
	button(MOUSE_BUTTON_LEFT, false, at)
	await step(2)

## The pictures of places show what he has seen and no more, wherever he is.
func _fog() -> void:
	_forget()
	_all()
	await _open("places")
	var bare := 0
	for p: Dictionary in Pages.known():
		if p.tab != "places": continue
		var m := UiPlates.material(Pages.short(p))
		need(m != null, p.id + " has its veil")
	await _still()
	for w: String in [Waters.HOME, "south", "north"]:
		var p: Dictionary = Pages.known().filter(func(q: Dictionary) -> bool: return q.tab == "places" and q.of == w)[0]
		var m := UiPlates.material(Pages.short(p))
		var at: Vector3 = m.get_shader_parameter("seen_at")
		if Play.S.places.has(w) or w == Waters.now: want(m.get_shader_parameter("seen") != null, "%s: what he has seen of it is known, from %s" % [w, at])
		else: bare += 1
	say("   %d waters he has never been in" % bare)
	UI.shut()

func _small() -> void:
	_forget()
	_all()
	await _open("people")
	var r := Rect2(Vector2.ZERO, B.size)
	for n: Control in B._thumbs + [B._scroll]:
		var g := Rect2(B._b.position + n.position * B._b.scale, n.size * B._b.scale)
		want(r.grow(1.0).encloses(g), "it fits a glass of %s: %s" % [B.size, g])
	UI.shut()

func _empty() -> void:
	_forget()
	var had: Dictionary = Play.S.feats
	Play.S.feats = {"v": 2, "begun": {}, "won": {}, "steps": {}}
	for t: Array in UiBook.TABS:
		await _open(t[0])
		if t[0] == "feats": want(B._cats.size() == 5 and B._tiles.size() == 7 and not B.unread("feats"), "achievements are all there from the beginning, none of them news: %d" % B._tiles.size())
		elif t[0] != "quests": want(B._entries(t[0]).is_empty() and B._tiles.is_empty(), "%s: nothing there, and no fault: %s" % [t[0], B._entries(t[0]).map(func(p: Dictionary) -> String: return p.id)])
		await snap("empty_" + t[0])
		UI.shut()
	Play.S.feats = had

func snap(n: String) -> void: if out: await pic(n)

# ---- pictures ----

func _look() -> void:
	_forget()
	_all()
	if Waters.now != "home": UiChart.see_all()
	else: for q: Array in [[0.0, 40.0, 30.0], [820.0, 700.0, 7.0], [720.0, -540.0, 7.0]]: UiChart.find(Vector2(q[0], q[1]), q[2])
	for q: Array in [["boar", 3], ["deer", 5], ["wolf", 1], ["reindeer", 1]]: Play.S.did["butchered:" + q[0]] = q[1]
	for q: Array in [["killed:boar", 11], ["killed:deer", 7], ["killed:wolf", 23], ["killed:oldman", 1], ["killed:brute", 2], ["looted:brute", 1], ["caught:fish", 12], ["built:pier", 1], ["high:mountain", 1], ["felled:parry", 4]]: Play.S.did[q[0]] = q[1]
	Feats.count("cooked", "roastBoar", 9)
	Feats.look()
	UI.quest_news = []
	UI.made_news = []
	for q: String in String(main.args.get("at", "quests,people,person.gamli,person.godwin,places,place.brynjasmark,place.steinborg,place.skuggaby,beasts,beast.old-man,person.thorgunna,feats,feat.fish,feat.base,feat.pier,feat.dark")).split(","):
		if q.begins_with("feat."):
			B._on.feats = q.substr(5)
			await _open("feats")
		else: await _open(q)
		await _still()
		await pic(q.replace(".", "_"))
		UI.shut()
		await secs(0.3)

const COUNTED := ["butchered:", "field:", "learnt:", "cooked:", "caught:", "reached:", "high:", "isle:", "felled:", "turned:", "built:", "task:", "hand:", "way:", "water:", "launched:"]

## A game as it may stand on its second evening, and one long gone on.
func _stands(late: bool) -> void:
	for k: String in Play.S.did.keys(): if COUNTED.any(func(c: String) -> bool: return k.begins_with(c)): Play.S.did.erase(k)
	for k: String in Play.S.seen.keys(): if k.begins_with("b_feat"): Play.S.seen.erase(k)
	Play.S.feats = {"v": 2, "begun": {}, "won": {}, "steps": {}}
	Play.S.fish = {}
	Play.S.runes = {}
	Feats.start()
	var L := [["butchered:boar", 7], ["butchered:deer", 2], ["felled:unseen", 1], ["cooked:roastBoar", 9], ["cooked:cider", 2], ["felled:parry", 3], ["hand:sword", 4], ["hand:bow", 3], ["isle:home.0", 1], ["isle:home.1", 1], ["high:home.0", 1], ["built:lampT", 1]]
	if late: L = [["butchered:boar", 104], ["butchered:deer", 61], ["butchered:wolf", 27], ["butchered:reindeer", 3], ["felled:unseen", 5], ["felled:parry", 22], ["felled:above", 6], ["hand:sword", 40], ["hand:bow", 30], ["hand:axe", 3], ["hand:spear", 2], ["hand:club", 1],
		["high:home.0", 1], ["high:home.1", 1], ["high:home.2", 1], ["reached:caveEnd", 1], ["water:south", 1], ["launched:faering", 1], ["launched:karve", 1], ["turned:season", 3], ["way:gate", 1], ["way:rope", 1]] \
		+ range(9).map(func(i: int) -> Array: return ["cooked:%d" % i, 2]) + range(8).map(func(i: int) -> Array: return ["isle:home.%d" % i, 1]) + Decor.FORMS.keys().slice(0, 7).map(func(k: String) -> Array: return ["built:" + k, 1]) + [["task:boars3", 1], ["task:fish5", 1], ["task:salt4", 1]]
	for q: Array in L: Play.S.did[q[0]] = q[1]
	for k: String in Fishes.ORDER.slice(0, 4 if late else 2): Play.S.fish[k] = {"n": 3, "cm": 30.0, "at": "Tangholm", "day": 4, "season": "autumn", "hour": 19.6}
	if late: for k: String in ["hare", "sugar"]: Play.S.runes[k] = 1
	Quests.look()
	UI.quest_news = []
	UI.made_news = []

## The achievements' page by the mouse: all categories at once, a press opens one, at what is new in it or nearest to done; each fits without a bar.
func _feats() -> void:
	_stands(true)
	want(B.unread("feats"), "something has been won and not looked at")
	await _open("feats")
	want(Feats.won(B._on.feats) or Feats.at(B._on.feats) > 0, "it opens at something new: " + B._on.feats)
	for t: Dictionary in Feats.groups():
		var news := UiBook._news(t.id)
		var now: UiTile = B._cats.filter(func(q: UiTile) -> bool: return q.id == t.id)[0]
		want(now.fresh == (news != ""), "%s: a red point only for what he has reached: %s" % [t.id, now.fresh])
		await _press(now)
		for i in 3: await get_tree().process_frame      # the rows find their places
		want(Feats.one(B._on.feats).group == t.id and B._tiles.size() == Feats.of(t.id).size() and B._tiles.map(func(q: UiTile) -> String: return q.id) == Feats.of(t.id).map(func(q: Dictionary) -> String: return q.id), "%s opens, at %s, in the order of the file" % [t.id, B._on.feats])
		want(news == "" or B._on.feats == news or t.id == "hunt", "at what is new: %s" % news)
		want(not B._scroll.get_v_scroll_bar().visible, "%s stands whole on its leaf" % t.id)
		want(B._tiles.all(func(q: UiTile) -> bool: return not q.fresh or Feats.some(q.id)), "nothing new about what he has not begun")
		for q: UiTile in B._tiles.duplicate():
			await _press(q)
			need(B._on.feats == q.id and q.button_pressed, "a press looks at " + q.id)
	want(not B.unread("feats"), "all looked at, nothing is new")
	var was: String = B._on.feats
	UI.shut()
	await _open("feats")
	want(B._on.feats == was, "opened again it lies where it lay: " + str(was))
	UI.shut()

func _medals() -> void:
	for late: bool in [false, true]:
		_stands(late)
		for g: Dictionary in Feats.groups():
			B._on.feats = UiBook._opens(g.id)
			await _open("feats")
			await pic("%s_%s" % ["late" if late else "early", g.id])
			UI.shut()
			await secs(0.2)

## One frame as he would have it: the game goes on by the time that has passed, once a picture (the bot's own steps are many to a picture).
func _frame(from: int) -> float:
	main.step(clampf((Time.get_ticks_usec() - from) / 1e6, 0.001, 0.05))
	await get_tree().process_frame
	return (Time.get_ticks_usec() - from) / 1000.0

## What it costs: shut nothing, open no frame of any length.
func _pace() -> void:
	_forget()
	_all()
	await secs(1.0)
	var calm := 0.0
	var before := Time.get_ticks_usec()
	var all := 0.0
	for i in 200:
		var t := await _frame(before)
		before = Time.get_ticks_usec()
		if i < 20: continue
		calm = maxf(calm, t)
		all += t / 180.0
	say("   shut, 180 frames: %.1f ms each, the longest %.1f" % [all, calm])
	for what: Array in [["known", func() -> void: Pages._known_at = []; Pages.known()], ["veils", func() -> void: for p: Dictionary in Pages.known(): if p.tab == "places": UiPlates.material(Pages.short(p))], ["laid out", func() -> void: B._laid = []; B._tab = "places"; B.visible = true; B.refresh(); B.visible = false]]:
		var from := Time.get_ticks_usec()
		what[1].call()
		say("   %s: %.1f ms" % [what[0], (Time.get_ticks_usec() - from) / 1000.0])
	for k in 2:
		for t: String in ["people", "places", "beasts", "feats", "quests"]:
			var a := Time.get_ticks_usec()
			UI.open("book", t)
			var open := (Time.get_ticks_usec() - a) / 1000.0
			var worst := 0.0
			var last := Time.get_ticks_usec()
			var there := 0.0
			var each := 0.0
			for i in 90:
				var ms := await _frame(last)
				last = Time.get_ticks_usec()
				worst = maxf(worst, ms)
				each += ms / 90.0
				if there == 0.0 and not UiPlates.busy(): there = (last - a) / 1000.0
			say("   %s, %s time: %.1f ms to open, then %.1f ms a frame, the longest %.1f, every picture there after %.0f ms" % [t, "first" if k == 0 else "second", open, each, worst, there])
			want(there > 0.0, "%s: every picture has come" % t)
			UI.shut()
			for i in 20: await get_tree().process_frame
