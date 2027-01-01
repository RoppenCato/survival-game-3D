class_name Play
extends RefCounted
## The play itself: what he carries, makes, eats and wears, what E does where he stands, the talk, the day, sleep, falling and waking, the save.
## Carried over from the browser version's play.js; the items and recipes are Data.items() (game/data/home/items.json).

const SLOTS := 24                    ## what his own bag holds; S.slots is as long as that and all the bags he has hung on (src/satchels.gd)
const CHAIN := ["shore", "house", "meat", "deer", "sleep", "boat", "east", "done"]

const FIRE_SEAT := {"x": -9.6, "z": 23.9, "yaw": -1.06}
const SAVES := "user://saves/"
const TRIAL := "user://trial_saves/"   ## where a run by script reads and writes: never the player's own

static var S := {}                   ## everything that is saved
static var ITEM := {}
static var RECIPES: Array = []
static var trial := false             ## a run by script that tries saving (tests/saved.gd)
static var slot := 1                 ## which of the saves
static var keep := true              ## tests play without saving
static var tool: Variant = null      ## the mallet, while he builds
static var talk: Variant = null      ## {who, t: lines, i, then: Callable, q: who stands there}
static var now := 0.0
static var _talked := {"t": -9.0, "p": Vector3.ZERO}   ## when and where the last talk ended
static var _later: Array = []
static var _hurt_at := -99.0
static var _spent_at := -9.0
static var _winded := false
static var _last_arm: Variant = null
static var _swam := false
static var _told := -9.0
static var _save_t := 0.0
static var _grave_t := 0.0

static func fresh() -> Dictionary:
	var empty := []
	empty.resize(SLOTS)
	return {"v": 2, "name": "", "slots": empty, "bags": [null, null, null, null], "bag_for": [[], [], [], []], "hand": -1, "away": false, "gear": {}, "arrows": 0, "flints": 0, "hp": 100.0, "st": 100.0, "q": "shore",
		"c1": {}, "c2": {}, "nock": "", "runes": {}, "rune_on": [], "rune_wait": {}, "seen": {"camp": 1, "meals": 1, "newcastle": 1}, "held": {}, "did": {}, "buffs": {}, "wait": {}, "gone": {}, "mend": [], "day": {"n": 1, "t": 8.0}, "cook": {}, "chest": {},
		"bed": null, "boat": null, "fog": "", "say": {}, "quests": {}, "tasks": {}, "wayside": {}, "p": null, "helm": null, "fleet": {"list": [], "at": 0, "n": 0}, "built": [], "painted": [], "torch_on": false, "aboard": 0, "pins": [], "played": 0.0,
		"season": "summer", "turned": 1, "follow": "", "track": [], "lying": [], "bodies": [], "making": {}, "slips": [], "isle": ISLE,
		"water": Waters.HOME, "world": "", "sheaf": {}, "paint": "whirl", "dye": {}, "trade": {}, "places": {}, "here": {}, "hird": {}, "raids": {}, "guarded": {}, "hird_home": 0, "high": {}, "crafts": {}, "honed": {}, "feats": {"v": 2, "begun": {}, "won": {}, "steps": {}}, "belt": [], "fish": {}, "fishing": {}}      # what is not named here is not there when a save is opened (take_over; every bot looks: Bot._errors)
		# which water he is in, what he left behind in the others (crossing.gd, OF_PLACE), and what else belongs to this place: free for whoever needs it

static func start() -> void:
	ITEM = Data.items().ITEM
	RECIPES = Data.items().RECIPES
	S = fresh()
	tool = null
	talk = null
	_talked.t = -9.0
	now = 0.0
	_later = []
	_hurt_at = -99.0
	_spent_at = -9.0
	_winded = false
	_last_arm = null
	_last_blade = null
	_swam = false
	_told = -9.0
	_save_t = 0.0
	Cooking.start()
	Feats.start()

static func hero() -> Variant:
	return Main.it.hero

## How far he is past a step of Arnor's chain: under nought before it.
static func at(q: String) -> int:
	return CHAIN.find(S.q) - CHAIN.find(q)

## Something done after a while, in the game's own time.
static func later(seconds: float, what_then: Callable) -> void:
	_later.append([seconds, what_then])

## A moment the quests may wait for: "talk:arnor:meet", "killed:boar", "slept" ...
static func did(what_was: String, n := 1) -> void:
	S.did[what_was] = S.did.get(what_was, 0) + n
	Quests.look()

# ---- the bag ----

static func count(it: String) -> int:
	if it in Goods.ARROWS: return sheaf(it)
	var n := 0
	for s in S.slots:
		if s and s.it == it: n += s.n
	return n

## Arrows of a kind in the quiver. The wooden and those of flint have places of their own in the save, the others lie in S.sheaf.
static func sheaf(it: String) -> int:
	return S.arrows if it == "arrow" else S.flints if it == "flintArrow" else int(S.get("sheaf", {}).get(it, 0))

static func _sheaf_add(it: String, n: int) -> void:
	if it == "arrow": S.arrows += n
	elif it == "flintArrow": S.flints += n
	else: S.get_or_add("sheaf", {})[it] = sheaf(it) + n

static func all_arrows() -> int:
	var n := 0
	for k: String in Goods.ARROWS: n += sheaf(k)
	return n

## The kind he draws next: the one he has chosen while there are any of it, else the best there is. "" with an empty quiver.
static func nocked() -> String:
	var k: String = S.get("nock", "")
	if k and sheaf(k) > 0: return k
	for q: String in Goods.ARROWS: if sheaf(q) > 0: return q
	return ""

## V with the bow in hand: the next kind he has.
static func next_arrows() -> void:
	var has: Array = Goods.ARROWS.filter(func(k: String) -> bool: return sheaf(k) > 0)
	if not hand_kind() in Arms.SHOOTS or has.size() < 2: return
	S.nock = has[(has.find(nocked()) + 1) % has.size()]
	Snd.say("take", 0.35, 1.3)
	UI.dirty()

static func _buffs(k: String) -> float:
	var n := 0.0
	for b in S.buffs.values(): n += b.get(k, 0)
	return n

static func max_hp() -> float: return Meals.HP + _buffs("hp") + float(ITEM.get(S.gear.get("neck"), {}).get("hp", 0))      # and what hangs round his neck
static func max_st() -> float: return Meals.ST + _buffs("st") + float(ITEM.get(S.gear.get("neck"), {}).get("st", 0))

static func hand_kind_of(it: Variant) -> String:
	return ITEM[it].get("hand", "") if it else ""

## Put in the bag, as much as there is room for; gives back how many there was not.
static func stow(it: String, n: int) -> int:
	var I: Dictionary = ITEM[it]
	var left := n
	if it in Goods.ARROWS:
		_sheaf_add(it, n)
		left = 0
	else:
		for l: Array in Satchels.order(it):      # first the bags that are meant for it, then everywhere
			for i: int in l:
				var s: Variant = S.slots[i]
				if left and s and s.it == it and s.n < I.max:
					var k := mini(left, int(I.max) - s.n)
					s.n += k
					left -= k
			for i: int in l:
				if not left: break
				if S.slots[i] != null: continue
				var k := mini(left, int(I.max))
				S.slots[i] = {"it": it, "n": k}
				left -= k
				if i == S.hand:      # the hand's place stands empty after his last axe is thrown: what lands there is seen in his hand, or, if it is nothing for a hand, his hand lets the place go
					if not I.has("hand"): S.hand = -1
					wear()
	return left

## Given to him. What the bag has no room for lies at his feet (src/lying.gd): nothing he has won is lost.
static func give(it: String, n := 1, quiet := false) -> int:
	var left := stow(it, n)
	var got := n - left
	var news: bool = got > 0 and not S.held.has(it)
	if got > 0: S.held[it] = S.held.get(it, 0) + got
	if not quiet and got: UI.toast(it, got)
	if left and not quiet:
		Lying.add(it, left)
		UI.note("The bag is full: the rest lies at your feet")
	if news: UI.fresh()
	if got: Quests.look()
	UI.dirty()
	return left

## Whether there is room for n of this, or for n things of any kind; if not he is told. Asked only before anything is spent (making, a swap, a roast on its spit):
## what he has won already is given, and what there is no room for lies at his feet.
static func room(it: Variant, n := 1) -> bool:
	if it in Goods.ARROWS: return true
	var most: int = ITEM[it].max if it else 1
	var left := n
	for s in S.slots:
		if s == null: left -= most
		elif s.it == it: left -= maxi(0, most - int(s.n))
	if left <= 0: return true
	UI.note("The bag is full")
	Snd.say("block", 0.25)
	return false

static func spend(it: String, n: int) -> void:
	if it in Goods.ARROWS: _sheaf_add(it, -n)
	else:
		for i in range(S.slots.size() - 1, -1, -1):
			var s = S.slots[i]
			if n <= 0 or s == null or s.it != it: continue
			var k := mini(n, s.n)
			s.n -= k
			n -= k
			if s.n <= 0:
				S.slots[i] = null
				if S.hand == i: S.hand = -1
		wear()
	UI.dirty()

static func can(c: Dictionary) -> bool:
	for k in c:
		if count(k) < c[k]: return false
	return true

static func pay(c: Dictionary) -> void:
	for k in c: spend(k, int(c[k]))

static func in_hand() -> Variant:
	if S.hand < 0 or S.away: return null
	var s = S.slots[S.hand]
	return s.it if s else null

static func hand_kind() -> String:
	return hand_kind_of(in_hand())

static func work(t: Variant) -> void:
	tool = t
	wear()

static func _first(kinds: Array, but: Variant = null) -> Variant:
	for k in kinds:
		for s in S.slots:
			if s and s.it != but and ITEM[s.it].get("hand", "") == k: return s.it
	return null

static var _last_blade: Variant = null      ## the one whose scabbard he wears

static func _sheathed() -> Variant:
	for s in S.slots: if s and Hero.SHEATH.has(s.it): return s.it
	return null

## What is seen on him: in his hands, on his back, at his belt, and his clothes.
static func wear() -> void:
	if Main.it == null or Main.it.hero == null: return
	var h = hero()
	var it = in_hand()
	var k := hand_kind_of(it)
	var loaded: bool = Fight.carrying() != null
	var wet: bool = S.aboard and not Hull.up or h.swim
	var busy: bool = loaded or wet or h.one.has("grab") or RaidLoot.held() != null or not Hook.on.is_empty()
	if loaded: k = ""
	if k in ["sword", "axe", "pick", "club", "cudgel"]: _last_arm = it
	h.give("R", tool if tool else null if busy or k == "" or k == "bow" else ITEM[it].model)
	# the torch goes in the shield's hand, and the shield on his back till it is put out (Robin, 2026-10-29)
	var both: bool = k in Arms.TWO      # what takes both hands leaves none for a torch or a shield
	# taken into both hands, a bow, a rod or a great weapon puts it out: it had burnt on unseen, and came along with whatever he took next (Robin, 2026-12-29)
	if S.torch_on and not busy and not tool and (both or k == "bow" or k == "rod"): S.torch_on = false
	var torch: bool = S.torch_on and k != "torch" and k != "bow" and k != "rod" and not both
	h.give("L", null if wet or tool else ITEM[it].model if k == "bow" else "torch" if torch else null)
	var on_arm: bool = S.gear.get("shield") != null and not torch and k != "bow" and k != "rod" and not both and not busy and not tool
	h.give("arm", Goods.shape(S.gear.shield) if on_arm else null)
	# what is not in his hands hangs on him: the shield on his back, the quiver at his hip under it, the sword or the axe in a ring at his belt
	var on_back: bool = S.gear.get("shield") != null and not on_arm
	var quiver: Variant = "quiver" if S.gear.get("quiver") else null
	h.give("shieldBack", Goods.shape(S.gear.shield) if on_back and not loaded else null)
	h.give("shieldLow", Goods.shape(S.gear.shield) if on_back and loaded else null)      # and lower, when he has a beast across his shoulders
	h.give("quiverHip", quiver if on_back or loaded else null)
	h.give("back", null if on_back or loaded else quiver)
	if not _last_arm or not count(_last_arm): _last_arm = _first(["sword", "axe"])
	var belt = _last_arm
	if belt and (it == belt and not busy and not tool or tool == ITEM[belt].model): belt = _first(["sword", "axe"], _last_arm)
	# a blade with a scabbard has the left side: in it, or in his hand and the scabbard empty; the axe then hangs at the right, where the quiver leaves room
	if it and Hero.SHEATH.has(it): _last_blade = it
	if not _last_blade or not count(_last_blade): _last_blade = _sheathed()
	if _last_blade:
		var m: String = ITEM[_last_blade].model
		var out: bool = h.in_hand.get("R") == m
		var axe = null if h.in_hand.has("quiverHip") or k == "axe" and not tool else _last_arm if not Hero.SHEATH.has(_last_arm) and _last_arm != it else _first(["axe"])
		if axe and tool == ITEM[axe].model: axe = null
		h.give("hip", Hero.SHEATH[_last_blade] if out else m + "+" + Hero.SHEATH[_last_blade])
		h.give("hipR", ITEM[axe].model if axe else null)
	else:
		h.give("hip", ITEM[belt].model if belt else null)
		h.give("hipR", null)
	h.torch_on = not wet and not tool and (k == "torch" or h.in_hand.get("L") == "torch")
	var w := {}
	for g in ["tunic", "trousers", "shoes", "hood", "cloak", "hands"]:
		w[g] = S.gear.get(g)
		if Garb.can_dye(w[g]): w[g + "_dye"] = Garb.dyed(w[g])
	if w != h.wear: h.dress(w)

## A slot chosen: a thing for the hand is taken or put away, food is eaten, gear is put on.
static func use(i: int) -> void:
	var s = S.slots[i]
	if s == null:
		if i < 6:
			S.hand = -1
			wear()
			UI.dirty()
		return
	var I: Dictionary = ITEM[s.it]
	if I.has("hand"):
		if i >= 6:
			var to := maxi(0, S.hand)
			for j in 6:
				if S.slots[j] == null:
					to = j
					break
			swap(i, to)
			i = to
		S.hand = -1 if S.hand == i and not S.away else i
		S.away = false
		Fight.let_go()
		Snd.say("draw", 0.25 if S.hand < 0 else 0.4)
		_reach_for()
	elif I.has("food"): _eat(i)
	elif I.has("holds"): Satchels.hang(i)
	elif I.has("gear"):
		var was = S.gear.get(I.gear)
		S.gear[I.gear] = s.it
		s.n -= 1
		if s.n <= 0: S.slots[i] = {"it": was, "n": 1} if was else null
		elif was: give(was, 1, true)
		Snd.say("take", 0.6, 0.8)
		wear()
		did("worn:" + str(S.gear[I.gear]))
	elif I.has("raw"): UI.note("Needs a fire")
	UI.dirty()

static func _hands_free() -> bool:
	var h = hero()
	return not (h.one or h.fixed or h.swim or h.dash or h.down or h.heavy)

## What he takes in hand is drawn, and what he puts away goes down; it never keeps him from a blow.
static func _reach_for() -> void:
	if not _hands_free():
		wear()
		return
	hero().act("idle", {"track": "draw", "dur": 0.38, "hit": 0.40, "soft": true, "body": 0.0, "chest": 0.6, "slow": 1.0, "on": wear})

static func off(g: String) -> void:
	var it = S.gear.get(g)
	if not it or give(it, 1, true): return
	S.gear[g] = null
	wear()
	UI.dirty()

static func _hand_right() -> void:
	if S.hand >= 0 and (S.hand > 5 or S.slots[S.hand] == null or not ITEM[S.slots[S.hand].it].has("hand")): S.hand = -1

static func swap(a: int, b: int) -> void:
	if a == b: return
	var x = S.slots[a]
	var y = S.slots[b]
	if x and y and x.it == y.it and y.n < ITEM[y.it].max:
		var k := mini(x.n, int(ITEM[y.it].max) - y.n)
		y.n += k
		x.n -= k
		if x.n <= 0: S.slots[a] = null
	else:
		S.slots[a] = y
		S.slots[b] = x
		if S.hand == a: S.hand = b
		elif S.hand == b: S.hand = a
	_hand_right()
	wear()
	UI.dirty()

## What somebody waits for is not thrown away (ITEM.keep).
static func may_drop(it: String) -> bool:
	if ITEM[it].get("keep", false): UI.note("Somebody is waiting for this")
	return not ITEM[it].get("keep", false)

## Thrown down: it lies at his feet.
static func drop(i: int) -> void:
	if S.slots[i] == null or not may_drop(S.slots[i].it): return
	Lying.add(S.slots[i].it, int(S.slots[i].n))
	S.slots[i] = null
	_hand_right()
	wear()
	UI.dirty()

static func _eat(i: int) -> void:
	var s: Dictionary = S.slots[i]
	var it: String = s.it
	var why := Meals.why_not(it)
	if why:
		UI.note(why)
		return
	s.n -= 1
	if s.n <= 0: S.slots[i] = null
	Meals.take(it)
	Snd.say("take", 0.6, 0.7)
	UI.toast(it, 0, "Emptied" if Meals.drinks(it) else "Eaten")
	UI.dirty()
	did("ate:" + it)
	if _hands_free():
		var h = hero()
		var full: bool = h.in_hand.get("R") != null
		if full and (h.in_hand.get("L") != null or h.in_hand.get("arm") != null): return
		h.act("idle", {"track": "eatL" if full else "eat", "dur": 1.1, "hit": 2.0, "soft": true, "body": 0.0, "chest": 0.5, "slow": 1.0})

# ---- making ----

static func pieces(k: String) -> Array:
	return Build.pieces.filter(func(p): return p.k == k)

static func near(list: Array, r: float) -> Variant:
	var p: Vector3 = hero().p
	var best = null
	var m := r
	for q in list:
		var d := Vector2(q.x - p.x, q.z - p.z).length()
		if d < m and absf(q.get("y", p.y) - p.y) < 1.6:
			m = d
			best = q
	return best

static func benches() -> Array: return Things.benches + pieces("bench")
static func by_bench() -> Variant: return near(benches(), 3.2)
static func by_fire() -> Variant: return near(fires(), 2.8)
static func by_loom() -> Variant: return near(pieces("loom"), 2.6)

static func known() -> Array:
	return RECIPES.filter(func(r): return S.held.has(r.key) and (not r.has("need") or S.held.has(r.need)))

static func by_what(r: Dictionary) -> bool:
	if not r.get("at"): return true      # by hand, anywhere
	match r.at:
		"bench": return by_bench() != null
		"loom": return by_loom() != null
		"clamp", "furnace", "anvil": return Smithy.by(r.at) != null
		"fire": return by_fire() != null
	return false

## Made at once, as the tests do it; the time it takes him is Crafting's.
static func make(r: Dictionary) -> bool:
	if r.get("at") == "fire" and by_what(r): return Cooking.lay(by_fire().id, r) > 0
	if not by_what(r) or not can(r.c) or not room(r.it, int(r.get("n", 1))): return false
	pay(r.c)
	Snd.say("chop", 0.35, 1.3)
	later(0.17, func(): Snd.say("chop", 0.3, 1.4))
	made(r)
	return true

## n of it are finished: they are his, and the first of its kind he puts on or takes in hand if that place is free.
static func made(r: Dictionary, n := 1) -> void:
	give(r.it, int(r.get("n", 1)) * n)
	var I: Dictionary = ITEM[r.it]
	var i := -1
	for j in S.slots.size():
		if S.slots[j] and S.slots[j].it == r.it: i = j
	if I.has("gear") and not S.gear.get(I.gear):
		if i >= 0: use(i)
	elif I.has("hand") and S.hand < 0 and i >= 0 and i < 6: use(i)
	did("made:" + r.it, n)
	for i_ in n: Smithy.made(r)
	save()

## A made thing taken apart for half of what went into it (Robin, 2026-11-11).
static func apart(i: int) -> bool:
	var s = S.slots[i]
	if s == null: return false
	return Crafting.apart("bag", i, s.it)

static func need(w: String) -> void:
	if now - _told < 2.5: return
	_told = now
	UI.note("It needs an axe" if w == "axe" else "It needs a pickaxe")

# ---- Arnor's chain and the talk ----

static func set_q(q: String) -> void:
	S.q = q
	did("q:" + q)
	UI.dirty()
	save()

static func mended_all() -> bool:
	return Waters.at_home() and HisWall.closed()

## Over Arnor's head: ! he has something to ask, ? he waits for what is done.
static func mark() -> String:
	match S.q:
		"shore": return "!"
		"house": return "?" if HisWall.enough() else ""
		"meat": return "?" if S.seen.has("boar") else ""
		"deer": return "?" if count("roastVenison") else ""
		"boat": return "!"
	return "!" if S.c1.get("arnor", 0) == 1 else ""

static func lines(id: String) -> Array:
	return Text.lines(id)

## One line of several, by turns.
static func line(id: String) -> Array:
	var a := lines(id)
	if a.is_empty(): return ["..."]
	S.say[id] = (S.say.get(id, -1) + 1) % a.size()
	return [a[S.say[id]]]

## What he says while he waits for something.
const WAITS := {"house": "line.arnor.wait.no-walls", "meat": "line.arnor.wait.meat", "deer": "line.arnor.wait.deer", "sleep": "line.arnor.evening"}

## What Arnor says now, and what follows: first what moves the chain on, then the graves he has seen, then the waiting.
static func _words() -> Array:
	var a = Ch1.arnor_words()
	if a: return a
	match S.q:
		"shore": return [lines("line.arnor.meet"), func(): _asked("meet", "house")]
		"house":
			if HisWall.enough(): return [lines("line.arnor.wall"), HisWall.bring]
		"meat":
			if S.seen.has("boar"): return [lines("line.arnor.deer.bow" if S.held.has("bow") else "line.arnor.deer"), func(): _asked("deer", "deer")]
		"deer":
			if count("roastVenison"): return [lines("line.arnor.supper"), _supper]
		"boat": return [lines("line.arnor.teach").slice(1), func():
			S.seen.mine = 1
			_asked("boat", "east")]
	if S.seen.get("graves", 0) == 1: return [lines("line.arnor.graves"), func():
		S.seen.graves = 2
		did("talk:arnor:graves")]
	if Ch1.unsaid_mended(): return [lines("line.arnor.mended"), did.bind("talk:arnor:steading")]
	var small := Tasks.words("Arnor", WAITS.has(S.q) and S.q != "deer")      # what the story has to say comes before his small quests
	if small: return small
	if WAITS.has(S.q): return [line(WAITS[S.q]), Callable()]
	return [Ch1._of("line.arnor.taught", {"n": "Arnor", "role": "whole" if S.seen.has("steading") else "burnt"}), Callable()]

static func _asked(moment: String, next: String) -> void:
	did("talk:arnor:" + moment)
	set_q(next)

## Somebody speaks: the lines one after another, then what follows. q: who it is, if they stand there to turn to him.
static func converse(who: String, t: Array, then := Callable(), q: Variant = null) -> void:
	hush()
	if t.is_empty(): t = ["..."]
	talk = {"who": who, "t": t, "i": 0, "then": then, "q": q}
	if q: q.talk = 1
	Snd.say("talk", 0.8)
	UI.speech(who, t[0], t.size() > 1)

static func speak() -> void:
	if talk == null:
		var w := _words()
		if w[0].is_empty(): return w[1].call()      # nothing new: what he does for him (src/crafts.gd)
		converse("Arnor", w[0], w[1])
		return
	talk.i += 1
	Snd.say("next", 0.8)
	if talk.i >= talk.t.size():
		var then: Callable = talk.then
		hush()
		if then.is_valid(): then.call()
		return
	UI.speech(talk.who, talk.t[talk.i], talk.i < talk.t.size() - 1)

static func hush() -> void:
	if talk == null: return
	if talk.q: talk.q.talk = 0
	talk = null
	_talked = {"t": now, "p": hero().p}
	UI.speech(null, null)

## The roast handed over: the day runs down to dusk while they eat by the fire (supper.gd).
static func _supper() -> void:
	UI.fade(func():
		spend("roastVenison", 1)
		did("gave:roastVenison:arnor")
		_asked("supper", "sleep")
		place_arnor(true)
		Supper.begin(), 0.5)

## Where Arnor is: at his bench, by the fire of an evening, by his boat, at the hero's home. He goes there when nobody sees him go.
static func place_arnor(at_once := false) -> void:
	var a = Main.it.smith
	if a == null: return
	var home = Ch1.arnor_at()
	var forge: Variant = Smithy.place_of_smith() if home else null
	var w := "forge" if forge else "home" if home else "boat" if S.q in ["boat", "east", "done"] else "fire" if S.q == "sleep" or S.day.t > 19.6 or S.day.t < 4.6 else "wall" if HisWall.at_work() else "bench"
	if a.at == w or not at_once and a.d < 26.0 or talk and talk.who == "Arnor": return
	match w:
		"forge": a.go(w, forge)
		"home": a.go(w, {"x": home.x, "z": home.z, "yaw": home.get("yaw", 0.0), "y": Land.height(home.x, home.z)})
		"fire": a.go(w, {"x": FIRE_SEAT.x, "z": FIRE_SEAT.z, "yaw": FIRE_SEAT.yaw, "y": Land.height(FIRE_SEAT.x, FIRE_SEAT.z)})
		"boat": a.go(w, Boat.stand())
		"wall": a.go(w, HisWall.STAND)
		_: a.go("bench", null)

## What lies on his rafters is his.
static func his(p: Dictionary) -> bool: return Build.framed(p)

# ---- fires and what hangs over them ----

static func fires() -> Array:
	var l := []
	if Things.fire: l.append({"id": "yard", "x": Things.fire.x, "y": Land.height(Things.fire.x, Things.fire.z), "z": Things.fire.z, "k": 1.25})
	for k: String in Hearths.HOT: for p in pieces(k): l.append({"id": Build.fire_name(p.x, p.y, p.z), "x": p.x, "y": p.y, "z": p.z, "k": 1.0}.merged(Hearths.spit(k, p)))
	return l + Village.fires

# ---- what E would do here ----

static func what() -> Variant:
	var h = hero()
	var p: Vector3 = h.p
	if h.down or S.aboard == 2 or Keeps.sits(): return null
	if Gudrun.asks(): return Gudrun.choice()
	if Rest.lies(): return {"label": "Get up", "x": h.p.x, "y": h.p.y + 1.0, "z": h.p.z, "go": Rest.up, "soft": true, "who": h}
	if not Hook.on.is_empty(): return Hook.asks()
	if Rite.quiet() and talk == null: return Rite.asks_him(p)      # nothing else is offered while it goes on
	if talk: return {"label": "Go on" if talk.i < talk.t.size() - 1 else "Leave", "go": speak, "bare": true}
	if now - _talked.t < 0.6 and p.distance_to(_talked.p) < 0.8: return null      # one press too many does not begin it all over
	if S.aboard:
		var to = Ship.ashore() if S.aboard == 3 else Boat.ashore()
		return {"label": "Step out on the ice" if to[2] else "Step ashore", "x": p.x, "y": p.y + 1.6, "z": p.z, "go": Ship.leave if S.aboard == 3 else Boat.leave, "who": h} if to else Wayside.over_water(p)
	if h.swim:      # over the side out of the water, or what floats there; nobody swings himself up with a deer on his back
		if Fight.carrying() != null: return null
		for o in [Boat.near(p), Ship.near(p), Lying.afloat(p)]: if o: return o
		return null
	if h.one.get("root") and not Fight.laying(): return null      # while he lays a beast down E is heard: he cuts it up as soon as his hands are free
	var great = RaidLoot.carry(p)
	if great: return great
	if Fight.carrying() != null:
		var o = Ch1.carry(p)
		if o == null: o = Runes.carry(p)
		if o: return o
		var his = Crafts.carry(p)
		if his: return his
		var t = near((Things.tables + pieces("butch")).filter(func(q): return not Fight.lies_on(q) and not Crafts.has(q)), 2.6)
		if t: return {"label": "Lay it on the table", "x": t.x, "y": t.y + 1.2, "z": t.z, "go": Fight.lay.bind(t)}
		var more = Fight.besides(p)
		if more: return more
		var shut = Build.door(p.x, p.y, p.z)      # his own door or gate before him: he shoves it open with his shoulder, and need not lay the beast down for it
		if shut and not shut.open and (shut.x - p.x) * sin(h.yaw) + (shut.z - p.z) * cos(h.yaw) > 0.0: return {"label": "Open", "x": shut.x, "y": shut.y + 1.3, "z": shut.z, "go": func(): Build.swing(shut); Snd.say("creak", 0.7)}
		return {"label": "Set it down", "x": p.x, "y": p.y + 1.9, "z": p.z, "go": Fight.set_down, "soft": true, "who": h}
	var all := []
	var fx := sin(h.yaw)
	var fz := cos(h.yaw)
	# what he looks at comes before what is behind him
	var add := func(label: String, x: float, y: float, z: float, d: float, go: Callable, more := {}):
		var a := Vector2(x - p.x, z - p.z).length()
		if a > 0.5: d += (1.0 - ((x - p.x) * fx + (z - p.z) * fz) / a) * 0.9
		var o := {"label": label, "x": x, "y": y, "z": z, "d": d, "go": go}
		o.merge(more)
		all.append(o)
	var far := func(q) -> float: return Vector2(q.x - p.x, q.z - p.z).length()
	var A = Main.it.smith      # what he has of the story comes before all else; something small he wants does not: he stood by the boat he had given, and she could not be boarded
	if A and A.d < (3.3 if Folk.had == A else 2.7) and absf(A.y - p.y) < 1.5:
		add.call("Talk", A.x, A.y + (1.5 if A.at == "fire" else 2.05), A.z, Crafts.waits(A, p) if mark() or Ch2.arnor_waits() else A.d * 0.7, speak, {"who": A})
	var laid = Fight.on_table()
	if laid and far.call(laid) < 2.5: add.call("Butcher it", laid.x, laid.y + 1.3, laid.z, -1.6, Fight.butcher.bind(laid))
	var dead = Fight.body()
	if dead: add.call("Take it up", dead.x, dead.y + 0.7, dead.z, far.call(dead) - 2.2, Fight.take_up.bind(dead), {"who": dead, "hold": Butchery.field.bind(dead), "sub": Butchery.told(dead)} if Butchery.can(dead) else {"who": dead})
	var door = Build.door(p.x, p.y, p.z)
	if door: add.call("Close" if door.open else "Open", door.x, door.y + 1.3, door.z, 0.6, func():
		Build.swing(door)
		Snd.say("creak", 0.7))
	for f in fires():
		if absf(f.x - p.x) < 3.0 and absf(f.z - p.z) < 3.0: Cooking.at_fire(f, far.call(f), p, add)
	for b in Things.beds + Build.pieces.filter(func(q: Dictionary) -> bool: return q.k in Build.BEDS) + Village.beds:
		if absf(b.x - p.x) < 2.0 and absf(b.z - p.z) < 2.0: _at_bed(b, far.call(b), p, add)
	for b in Things.chests + pieces("chest"):
		if far.call(b) < 1.7 and absf(b.y - p.y) < 1.0: add.call("Open %s's chest" % Crafts.owner_of(chest_id(b)) if Crafts.owner_of(chest_id(b)) else "Open the chest", b.x, b.y + 0.9, b.z, far.call(b) - 0.2, func(): UI.open("bag", chest_id(b)))
	var bench = near(benches(), 1.9)
	if bench: add.call("Work at the bench", bench.x, bench.get("y", p.y) + 1.35, bench.z, far.call(bench) + 0.1, func(): UI.open("bag", "at:bench"))
	var boat = Boat.near(p)
	if boat: add.call(boat.label, boat.x, boat.y, boat.z, boat.d, boat.go)
	Ch1.what(add, p, h)
	Keeps.what(add, p)
	Crafts.what(add, p)
	Decor.what(add, p)
	RaidLoot.what(add, p)
	Trolls.what(add, p)
	var fights := Fight.at_him()      # small things on the ground wait until it is over
	if not fights: Lying.what(add, p)
	if not fights: Pets.what(add, p)
	Frost.what(add, p)
	if not fights: Wayside.what(add, p)
	if not Cave.inside(): Runes.what(add, p)
	var litter = null if fights else Gather.by_hand(h)
	# a bush waits for whoever he turns to, however near it stands
	if litter and all.any(func(o: Dictionary) -> bool: return o.label == "Talk" and Vector2(o.x - p.x, o.z - p.z).normalized().dot(Vector2(fx, fz)) > 0.5): litter = null
	# grass grows everywhere, before a bench and a yard as well: a tuft waits when there is something else he looks at
	if litter: add.call(litter.label, litter.x, litter.y, litter.z, litter.d + (0.25 if litter.g.k != "grass" or all.is_empty() else 1.15), func(): Gather.take(litter.g, h), {"g": litter.g})
	var best = null
	for o in all:
		if best == null or o.d < best.d: best = o
	return best if best or fights else Wayside.over_water(p)

static func _at_bed(b: Dictionary, d: float, p: Vector3, add: Callable) -> void:
	if d > 1.7: return
	if b.get("y") == null: b.y = maxf(Land.height(b.x, b.z), Build.deck(b.x, b.z, p.y + 0.3))
	if absf(b.y - p.y) > 1.0: return
	var guest: bool = Village.beds.has(b)
	var arnors: bool = Things.beds.has(b)
	if arnors and at("meat") < 0: return
	if Raid.here != "": return      # nobody lies down in a house he is raiding
	if guest and Houses.between(p.x, p.z, b.x, b.z, p.y): return      # he stands outside, against the wall it is by
	var more := Rest.hint(b, arnors or guest or Build.ceiling(b.x, b.z, b.y) < 1e8 or Houses.roof_over(b.x, b.z, b.y) < 1e8)
	add.call(more.rows[Rest.pick].t, b.x, b.y + 0.9, b.z, d - 0.3 + (0.0 if Rest.dark() or S.q == "sleep" else 0.6), Rest.go.bind(more.rows), more)

static func chest_id(b: Dictionary) -> String:
	return "c%.1f,%.1f" % [b.x, b.z]

static func chest(id: String) -> Array:
	if not S.chest.has(id):
		var c := []
		c.resize(12)
		var laid: Array = Things.chests.filter(func(b: Dictionary) -> bool: return b.has("in") and chest_id(b) == id)      # one that was left somewhere with something in it: tools/world, "chests"
		if laid:
			for it: String in laid[0].in: c[c.find(null)] = {"it": it, "n": int(laid[0].in[it])}
		elif Waters.at_home() and not Things.chests.is_empty() and id == chest_id(Things.chests[0]):
			c[0] = {"it": "torch", "n": 2}
			c[1] = {"it": "berries", "n": 4}
			c[2] = {"it": "fiber", "n": 4}
		S.chest[id] = c
	return S.chest[id]

# ---- sleep, falling, waking ----

static func new_day(p: Variant) -> void:
	S.day.n += 1
	Gather.regrow(p)
	Cave.regrow()
	Ch1.morning()

static func sleep(b: Dictionary) -> void:
	var h = hero()
	hush()
	h.fixed = Rest.laid(b)
	S.away = true
	wear()
	S.bed = {"x": b.x, "y": b.y, "z": b.z}
	UI.fade(func():
		S.day.t = 6.1
		S.hp = max_hp()
		S.st = max_st()
		Cooking.done_all()     # the night has gone for what hangs over the fire too, and for the next berry
		S.wait = {}
		new_day(null)
		if S.q == "sleep":
			set_q("boat")
			Boat.ready()
		Fight.calm(false)
		place_arnor(true)
		wake_at(b.x, b.z, b.y)
		did("slept")
		Rested.from(b)
		save(), 1.6, "Night")

static func wake_at(x: float, z: float, y: Variant = null, slow := false) -> void:
	var h = hero()
	h.fixed = null
	h.down = false
	S.away = false
	var to := Vector2(x, z)
	if y != null: to = _beside(x, z, y)
	h.p = Vector3(to.x, y if y != null else Land.height(to.x, to.y), to.y)
	h.drawn = h.p.y
	h.v = Vector3.ZERO
	h.ground = true
	h.act("standup", {"from": 0.0 if slow else 0.35, "to": 0.98, "dur": 4.6 if slow else 2.2, "hit": 2.0, "root": true, "k": 200.0})
	wear()

## Free floor beside a bed, on the bed's own side of the wall.
static func _beside(x: float, z: float, y: float) -> Vector2:
	for i in 7:
		var r := 1.1 + i * 0.2
		for j in 13:
			var q := Vector2(x + cos(j * 0.5) * r, z + sin(j * 0.5) * r)
			if Main.it.clear(q.x, q.y) and not Houses.between(x, z, q.x, q.y, y): return q
	return Vector2(x, z)

## He falls: he wakes where he last slept, or by the wreck, and has lost nothing.
static func die() -> void:
	var h = hero()
	if h.down: return
	h.down = true
	Main.it.building(false)
	Fight.set_down()
	hush()
	UI.shut()
	Fight.let_go()
	Snd.say("die", 1.4)
	h.act("death", {"from": 0.0, "to": 1.0, "dur": 1.55, "hit": 2.0, "root": true, "stay": true, "k": 16.0})
	later(2.6, func(): UI.fade(func():
		h.one = {}
		S.hp = roundf(max_hp() * 0.6)
		S.st = max_st()
		if Cave.inside(): Cave.leave(true)
		Hull.bereft()
		Fight.calm(true)
		if S.bed: wake_at(S.bed.x, S.bed.z, S.bed.y)
		elif Waters.at_home(): wake_at(Main.it.wake.x, Main.it.wake.z, null, true)
		else: wake_at(Crossing.shore().x, Crossing.shore().z, null, true)
		if Ice.grown > 0.5: S.c1.over = 1     # she lies frozen in where she is: he can walk to her, and if he does not, she comes in spring
		else: boat_to(h.p)
		UI.dirty()
		save(), 0.8))

## Neither a fall nor the thaw leaves him on an island with no way off it (nobody swims so far): his boat, if she lies by another, has drifted in at the shore nearest to him.
static func boat_to(p: Vector3) -> void:
	var here = Land.land_at(p.x, p.z)
	if S.boat == null and not Waters.at_home() and Ship.at() and here != Land.land_at(Ship.at().x, Ship.at().z):      # there she is all he has
		var q := _landing(Vector2(p.x, p.z), 4, 63, -1.3)
		if q.is_empty(): return
		Ship.put(q.bx, q.bz, q.a)
		UI.note("She has drifted in at the shore here")
		return
	if S.boat == null or here == Land.land_at(S.boat.x, S.boat.z): return
	if Ship.at() and here == Land.land_at(Ship.at().x, Ship.at().z): return
	var b := _landing(Vector2(p.x, p.z), 4, 63)
	if b.is_empty(): return
	S.boat = {"x": b.bx, "z": b.bz, "yaw": b.a}
	Boat.start_over()
	UI.note("Your boat has drifted in at the shore here")

# ---- the day ----

static func hurt() -> void: _hurt_at = now

static func tire(n: float) -> bool:
	if S.st < 4.0: return false
	S.st = maxf(0.0, S.st - n)
	_spent_at = now
	return true

static func tick(dt: float) -> void:
	now += dt
	S.played += dt
	for i in range(_later.size() - 1, -1, -1):
		_later[i][0] -= dt
	for l in _later.filter(func(q): return q[0] <= 0.0):
		_later.erase(l)
		l[1].call()
	var h = hero()
	if h.swim != _swam:
		_swam = h.swim
		wear()
	var day: Dictionary = S.day
	var was: float = day.t
	if not (h.fixed and h.fixed.get("lie")): day.t += dt / (45.0 if day.t > 21.8 or day.t < 4.4 else 95.0)
	if was < 6.1 and day.t >= 6.1: new_day(h.p)   # a night he sat through is a night all the same
	if day.t >= 24.0: day.t -= 24.0
	for k in S.wait:
		if S.wait[k] > 0.0: S.wait[k] -= dt
	for k in S.buffs.keys():
		S.buffs[k].t -= dt
		if S.buffs[k].t <= 0.0:
			S.buffs.erase(k)
			UI.dirty()
	_breath(dt, h)
	Cooking.tick(dt)
	_save_t += dt
	if _save_t > 10.0:
		_save_t = 0.0
		save()
	if not S.seen.has("graves") and at("house") >= 0 and Waters.at_home() and Vector2(h.p.x + 17.0, h.p.z - 4.0).length() < 7.0 and h.speed < 1.0:
		_grave_t += dt
		if _grave_t > 2.5: S.seen.graves = 1
	if randf() < dt: place_arnor(false)
	if talk and (talk.q.d if talk.q else Main.it.smith.d if talk.who == "Arnor" and Main.it.smith else 0.0) > 4.5: hush()

static func _breath(dt: float, h: Variant) -> void:
	if not h.down and S.hp > 0.0:
		var quiet: bool = now - _hurt_at > 8.0
		var more := Meals.mends(quiet, quiet and (Fish.rests() or near(fires(), 4.2) != null) and not Digest.quarry())
		if more > 0.0: S.hp = minf(max_hp(), S.hp + dt * more)
	if h.speed > Hero.SPRINTS and not h.swim: S.st = maxf(0.0, S.st - dt * 7.0 * Meals.ease())      # in the air as on the ground (Robin, 2026-12-30)
	elif h.hauls(): S.st = maxf(0.0, S.st - dt * 14.0 * Meals.ease())      # he runs with a beast on his shoulders, at twice the breath (Robin, 2026-12-28)
	elif now - _spent_at > 0.7: S.st = minf(max_st(), S.st + dt * Meals.BREATH * Garb.eased() * Meals.wind())
	if S.st <= 0.0: _winded = true
	if S.st > 25.0: _winded = false
	Main.it.hands.wind = S.st > 0.0 and not _winded

# ---- the save ----

static func folder() -> String: return SAVES if keep else TRIAL
## A run by script has its slots for itself: several run at once, and each would find another's game there. From 100 on they are legs that go on from one run to the next (tests/wayne.gd).
static func path(n: int) -> String: return "%s%s%d.save" % [folder(), "" if keep or n >= 100 else "run%d_" % OS.get_process_id(), n]

static func save() -> void:
	if not (keep or trial) or Main.it == null or Main.it.hero == null: return
	var h = hero()
	if h.down: return
	pack()
	S.when = Time.get_unix_time_from_system()
	DirAccess.make_dir_recursive_absolute(folder())
	# written beside and moved over, so that a crash in the middle never hurts the save
	var f := FileAccess.open(path(slot) + ".new", FileAccess.WRITE)
	if f == null: return
	f.store_string(var_to_str(S))
	f.close()
	DirAccess.rename_absolute(path(slot) + ".new", path(slot))

## What the parts of the world know of themselves is written into S.
static func pack() -> void:
	var h = hero()
	S.world = Waters.world      # the world he stands in, whoever made S: a save never leads into another
	if not S.aboard and not h.fixed and not Cave.inside() and not Ship.on_deck(): S.p = [h.p.x, h.p.y, h.p.z, h.yaw]
	S.helm = [Ship.at().x, Ship.at().z, Ship.at().yaw] if S.aboard == 3 and Ship.at() else null      # saved under way he is at her helm again, not back on the quay he left from
	S.fog = UI.fog()
	S.built = Build.save()
	S.painted = Paint.save()
	S.bodies = Fight.keep()
	RaidSite.keep()

static func read(n: int) -> Variant:
	if not FileAccess.file_exists(path(n)): return null
	var d = str_to_var(FileAccess.get_file_as_string(path(n)))
	return d if d is Dictionary and d.get("v") == 2 else null

const COPIES := 60                 ## so many of each place are kept; some 25 kB each

## Where copies of the saved games lie (Robin, 2027-01-01: "Maybe you should do some safe backup of the game so no choices ruin the world"; how is mine).
static func kept() -> String: return folder().trim_suffix("/") + "_kept/"

## A copy of the game in a place as it is now, under the hour it was written: made when it is opened, and before it makes room for another or is thrown away. None where the last copy is the same.
static func keep_copy(n: int) -> void:
	if not FileAccess.file_exists(path(n)): return
	var own := path(n).get_file().get_basename() + "_"
	DirAccess.make_dir_recursive_absolute(kept())
	var L := Array(DirAccess.get_files_at(kept())).filter(func(f: String) -> bool: return f.begins_with(own))
	L.sort()
	if L and FileAccess.get_md5(kept() + L[-1]) == FileAccess.get_md5(path(n)): return
	var t := Time.get_datetime_dict_from_unix_time(FileAccess.get_modified_time(path(n)) + int(Time.get_time_zone_from_system().bias) * 60)
	var to := "%s%04d-%02d-%02d_%02d%02d%02d.save" % [own, t.year, t.month, t.day, t.hour, t.minute, t.second]
	if DirAccess.copy_absolute(path(n), kept() + to) != OK:
		push_warning("no copy could be made of " + path(n))
		return
	if not to in L: L.append(to)
	L.sort()
	while L.size() > COPIES: DirAccess.remove_absolute(kept() + str(L.pop_front()))

static func forget(n: int) -> void:
	keep_copy(n)
	if FileAccess.file_exists(path(n)): DirAccess.remove_absolute(path(n))

## A save read as far as it can be: what is not of its own kind is as at the beginning.
static func take_over(d: Dictionary) -> void:
	var F := fresh()
	for k in F:
		if d.has(k) and (F[k] == null or typeof(d[k]) == typeof(F[k]) or F[k] is float and d[k] is int): F[k] = d[k]
	Satchels.take_over(F, d.has("bag_for"))
	for i in F.slots.size():
		var s = F.slots[i]
		if not (s is Dictionary and ITEM.has(s.get("it")) and s.get("n", 0) > 0): F.slots[i] = null
	for g in F.gear.keys():
		if not ITEM.has(F.gear[g]): F.gear.erase(g)
	if F.c1.has("autumn") and not d.has("season"):   # a save from before the year was kept
		F.season = "autumn"
		F.turned = int(F.day.n)
	Cooking.read(F.cook)
	Meals.read(F)
	Tasks.take_over(F)
	Feats.take_over(F)
	Runes.take_over(F, d)
	Camp.take_over(F, d)
	if not CHAIN.has(F.q): F.q = "shore"
	if not F.hp > 0.0: F.hp = 60.0
	F.aboard = 0
	F.away = false
	if d.get("isle", 1) != ISLE and F.water == Waters.HOME and Waters.world == "": _moved(F, d.get("isle", 1))
	F.isle = ISLE
	S = F

## The nearest place to stand, within ten metres of one: dry, and nothing solid on it.
static func _dry(x: float, z: float) -> Variant:
	for i in 160:
		var q := Vector2(x, z) + Vector2.from_angle(i * 2.4) * sqrt(i) * 0.8
		if Land.coast(q.x, q.y) > 1.5 and Things.near(q.x, q.y).all(func(s): return Vector2(s[0], s[1]).distance_to(q) > s[2] + 0.4): return q
	return null

const ISLE := 4          ## how the land lies: 2 since the starter island grew and the mountain rose, 3 since the starter island is flat (both 2026-12-28), 4 since the rivers run in valleys (2026-12-30)

## A save from when the land lay otherwise: he, his boat and what lies about stand where there is ground, or water, for them now.
static func _moved(F: Dictionary, was: int) -> void:
	var other := func(x: float, z: float) -> bool: return Land.by_new_river(x, z) if was > 2 else Land.by_new_river(x, z) or x > -250.0 and x < 150.0 and absf(z) < 190.0 or x > 425.0 and x < 705.0 and z > -325.0 and z < 100.0      # the starter island, the mountain
	if F.p is Array and other.call(F.p[0], F.p[2]):
		var to: Variant = _dry(F.p[0], F.p[2])
		if to == null and F.bed: to = _dry(F.bed.x + 1.2, F.bed.z)
		F.p = null if to == null else [to.x, maxf(Land.height(to.x, to.y), Things.slab_at(to.x, to.y, Land.height(to.x, to.y) + 2.5)), to.y, F.p[3]]      # null: by the wreck
	if F.boat and Land.coast(F.boat.x, F.boat.z) > -1.5: F.boat = null
	_let_down(F, other)
	if was < 3: F.bodies = []
	for q in F.bodies: if q is Dictionary and q.has("at") and other.call(q.at[0], q.at[1]): q.erase("lies")      # laid on the ground anew
	for q in F.lying:
		if not (q is Dictionary and q.has("y")) or was > 2 and not other.call(q.x, q.z): continue
		if q.x > Land.UNDER:      # the cave is another: what lay in it lies before its mouth
			q.x = Data.home().mouth.x + randf_range(-2.0, 2.0)
			q.z = Data.home().mouth.z + randf_range(2.0, 5.0)
		q.y = maxf(Land.height(q.x, q.z), 0.0)

## What he had built there comes down, or up, with the ground, each house as a whole: the lowest of it onto the ground. Not in Arnor's yard, where the land is as it was, and nothing over water.
static func _let_down(F: Dictionary, other: Callable) -> void:
	var rest: Array = F.built.filter(func(q: Array) -> bool: return q.size() > 4 and other.call(q[1], q[3]) and Vector2(q[1] + 8.0, q[3] - 14.0).length() > 33.0)
	while rest.size():
		var one: Array = [rest.pop_back()]
		var i := 0
		while i < one.size():
			for j in range(rest.size() - 1, -1, -1):
				if Vector2(rest[j][1] - one[i][1], rest[j][3] - one[i][3]).length() < 3.2:
					one.append(rest[j])
					rest.remove_at(j)
			i += 1
		if one.any(func(q: Array) -> bool: return q[0] == "pier" or q[0] == "slip" or Land.coast(q[1], q[3]) > 0.0 and Land.height(q[1], q[3]) < 0.0): continue
		var over := INF
		for q: Array in one: over = minf(over, q[2] - Land.height(q[1], q[3]))
		if over > -0.4 and over < 0.7: continue
		for q: Array in one: q[2] -= over - 0.15
		if F.bed is Dictionary and one.any(func(q: Array) -> bool: return Vector2(q[1] - F.bed.x, q[3] - F.bed.z).length() < 1.0) and F.bed.has("y"): F.bed.y -= over - 0.15

## Set the world as the save has it (after the world stands).
static func settle() -> void:
	Build.load_saved(S.built)
	HisWall.settle()
	Paint.load_saved(S.painted)
	Gather.settle()
	Boat.start_over()
	Ice.settle()
	if S.helm and Ship.stage() > 2 and Ship.at():
		Ship.put(S.helm[0], S.helm[1], S.helm[2])
		Ship.helm()
	elif S.p:
		var h = hero()
		h.p = Vector3(S.p[0], S.p[1], S.p[2])
		if Waters.now == "south" and not S.seen.has("newcastle"):      # a game from before the castle was built anew, with other houses and a higher yard: he wakes within its gate
			S.seen.newcastle = 1
			if Vector2(h.p.x - 4.0, h.p.z - 40.0).length() < 46.0 and h.p.y > 72.0: h.p = Vector3(34.5, Land.height(34.5, 46.5), 46.5)
			else: h.p = Village.woken(h.p)                                    # and in the town, whose houses stand otherwise now: nobody wakes in a wall
		h.drawn = h.p.y
		h.yaw = S.p[3]
		Main.it.view.yaw = h.yaw
	elif Ship.stage() > 2 and Ship.at(): Ship.helm()      # he left off at sea, on his way into this water
	wear()
	Fight.put_back(S.bodies)
	place_arnor(true)

## Chapter 1 from its start (Robin, 2026-11-14): chapter 0 behind him, his boat beside him on the big island's shore, and what he has by then (the list is mine).
static func chapter_one() -> void:
	var s := fresh()
	s.name = S.get("name", "")
	var bag := [["woodSword", 1], ["stoneAxe", 1], ["stonePick", 1], ["bow", 1], ["torch", 2], ["roastVenison", 4], ["berryDrink", 4], ["wood", 24], ["stone", 16], ["fiber", 14], ["berries", 8], ["leather", 3]]
	for i in bag.size(): s.slots[i] = {"it": bag[i][0], "n": bag[i][1]}
	s.hand = 0
	s.gear = {"quiver": "quiver", "shield": "shield", "tunic": "tunic", "trousers": "trousers", "shoes": "shoes"}
	s.arrows = 24
	s.q = "east"
	s.day = {"n": 3, "t": 8.5}
	var green: Array = Data.home().v_places[0].focus
	var b := _landing(Vector2(green[0], green[1]))
	s.p = [b.x, Land.height(b.x, b.z), b.z, atan2(AslaksYard.SHIP.x - b.x, AslaksYard.SHIP.z + 5.0 - b.z)]      # the first he sees is Old Aslak's yard with the ship on the slip
	s.boat = {"x": b.bx, "z": b.bz, "yaw": b.a}
	var straw: Dictionary = Things.beds[0]
	s.bed = {"x": straw.x, "y": straw.y, "z": straw.z}     # he has slept in Arnor's house
	s.mend = [HisWall.GAP]
	for k in ["woke", "mine", "off", "bench", "boar", "deer", "graves", "whole", "arrows"]: s.seen[k] = 1
	for k in ["wood", "stone", "fiber", "berries", "leather", "sinew", "antler", "boarMeat", "venison", "roastBoar", "roastVenison", "berryDrink", "quiver", "arrow", "stoneAxe", "stonePick", "woodSword", "bow", "torch", "shield", "tunic", "trousers", "shoes"]: s.held[k] = 1
	S = s
	Quests.skip_chapter(0)

## The shore nearest a place, with water deep enough for a boat before it. from: how near it may be; ways: how many tenths round it is looked for.
static func _landing(to: Vector2, from := 30, ways := 40, deep := -0.55) -> Dictionary:
	var best := {}
	for i in ways:
		var a := 1.2 + i * 0.1
		var o := Vector2(sin(a), cos(a))
		for r in range(from, 220):
			var at_ := to + o * r
			if Land.coast(at_.x, at_.y) > 3.4: continue
			for q in range(3, 24):
				if Land.height(at_.x + o.x * q, at_.y + o.y * q) < deep:
					if best.is_empty() or r < best.r: best = {"r": r, "x": at_.x, "z": at_.y, "bx": at_.x + o.x * (q + 0.5), "bz": at_.y + o.y * (q + 0.5), "a": a}
					break
			break
	return best

## Until the village's blót only what makes a camp (camp.gd).
static func may_build(k: String) -> bool: return Camp.may(k) and Ch1.may_build(k)
