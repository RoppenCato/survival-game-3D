class_name UiFacts
extends RefCounted
## What a thing is and does, in numbers, for the card by the pointer and the crafting board: {name, sub, rows: [[words, its number, that of what he has now]], now: the name of what he has now, or ""}.
## The numbers are the game's own, asked for where they are used (Fight, the thing's data): nothing here is written twice.

const ARMS := ["sword", "spear", "club", "great", "long", "throw"]                        ## what is only for fighting: these are measured against each other

static func of(it: String, beside := true) -> Dictionary:
	var I: Dictionary = Play.ITEM[it]
	var other := like(it) if beside else ""
	var mine := numbers(it)
	var his := numbers(other) if other else {}
	var rows := []
	for k: String in mine: rows.append([k, mine[k], his.get(k, "") if other else ""])
	for k: String in his: if not mine.has(k): rows.append([k, "", his[k]])
	return {"name": I.n, "sub": words(it), "rows": rows, "now": Play.ITEM[other].n if other else "", "rare": I.get("rare", false)}

static func words(it: String) -> String: return Text.file("ui").get("item." + it, Play.ITEM[it].get("t", ""))

static func _kind(it: String) -> String: return Play.ITEM[it].get("hand", "")

## What he has now that does the same: the meal or the drink in him, what he wears there, the best tool of the kind, the weapon in his hand or the best he carries. "" when he has none, or it is this very thing.
static func like(it: String) -> String:
	var I: Dictionary = Play.ITEM[it]
	if I.has("gear"):
		var on: Variant = Play.S.gear.get(I.gear)
		return on if on and on != it and I.gear != "quiver" else ""
	if Meals.of(it):      # what is in him now, and would make room for it
		var in_him: String = Play.S.buffs.get(Meals.of(it), {}).get("it", "")
		return in_him if in_him != it else ""
	var k := _kind(it)
	if k in ["", "rod", "torch"]: return ""
	var same: Array = ARMS if k in ARMS else Arms.SHOOTS if k in Arms.SHOOTS else [k]
	var best := ""
	for s: Variant in [Play.S.slots[Play.S.hand] if Play.S.hand >= 0 else null] + Play.S.slots:
		if s == null or not _kind(s.it) in same: continue
		if s.it == it: return ""
		if best == "" or worth(s.it) > worth(best): best = s.it
		if s == Play.S.slots[Play.S.hand] and Play.S.hand >= 0 and k in ARMS: return best      # what he fights with is what he asks about
	return best

static func worth(it: String) -> float: return float(Play.ITEM[it].get("pw", 1.0)) * (Fight.CROSS.d / Fight.BOW.d if _kind(it) == "cross" else float(Fight.arm(it).d) if Fight.ARM.has(_kind(it)) and _kind(it) != "bow" else 1.0)

static func _n(x: float) -> String:
	return "%d" % roundi(x) if absf(x - roundf(x)) < 0.05 else "%.1f" % x

## How many blows of it fall in a second when they follow each other.
static func pace(it: String) -> float:
	var k := _kind(it)
	var s: String = {"spear": "stab", "axe": "club", "pick": "club", "great": "great1", "long": "long1", "throw": "throwAxe"}.get(k, k)
	return float(Fight.arm(it).get("quick", 1.0)) / float(Fight.STROKE.get(s, Fight.STROKE.cut1).dur)

## {words: number}, in the order they are shown.
static func numbers(it: String) -> Dictionary:
	var I: Dictionary = Play.ITEM[it]
	var k := _kind(it)
	var pw := float(I.get("pw", 1.0))
	var o := {}
	if I.has("holds"): o["Places"] = str(int(I.holds))
	if k == "bow":
		o["Damage"] = _n(Fight.BOW.d * pw)
		o["Drawn in"] = "%s s" % _n(Fight.BOW.draw)
	elif k == "cross":
		o["Damage"] = _n(Fight.CROSS.d * pw)
		o["Loaded in"] = "%s s" % _n(Fight.STROKE.loadCross.dur)
	elif k == "throw":
		var A := Fight.arm(it)
		o["Damage"] = _n(A.d * pw * Fight.THROW[k].m)
		o["Throws a second"] = "%.1f" % pace(it)
		o["Breath a throw"] = _n(Fight.THROW[k].cost)
	elif Fight.ARM.has(k):
		var A := Fight.arm(it)
		if k == "axe": o["Felling"] = "x %s" % _n(pw)
		if k == "axe": o["Fells old pines"] = "yes" if pw > 1.0 else "no"
		if k == "pick": o["Breaking stone"] = "x %s" % _n(pw)
		o["Damage"] = _n(A.d * pw)
		if Fight.THROW.has(k): o["Thrown"] = _n(A.d * pw * Fight.THROW[k].m)
		o["Reach"] = "%s m" % _n(A.reach)
		if k in Arms.TWO: o["Swings over"] = "%d°" % roundi(rad_to_deg(A.get("arc", 1.05)) * 2.0)
		o["Blows a second"] = "%.1f" % pace(it)
		if k in ARMS: o["Breath a blow"] = _n(A.cost)
		if A.has("hook"): o["Drags a shield down"] = "at the second blow"
		if A.has("crush"): o["Wears a guard down"] = "in %d blows" % ceili(100.0 / A.crush)
		if A.has("back"): o["From behind"] = "x %s" % _n(A.back)
		if A.get("open", 1.5) > 1.5: o["On one who stands open"] = "x %s" % _n(A.open)
	if k in Arms.TWO: o["Takes"] = "both hands"
	if it in Goods.ARROWS:
		var bow := ""
		for s: Variant in Play.S.slots: if s and _kind(s.it) == "bow" and (bow == "" or worth(s.it) > worth(bow)): bow = s.it
		o["Damage from your bow" if bow else "Damage from a bow"] = _n(Fight.BOW.d * float(Play.ITEM[bow].get("pw", 1.0) if bow else 1.0) * float(I.arrow.m))
		if I.arrow.get("pierce"): o["Mail stops of it"] = "little"
	if I.get("gear") == "shield":
		o["Stops of a blow"] = "%d in 100" % roundi(100.0 - float(I.get("guard", Fight.THROUGH.shield)) * 100.0)
		if I.get("breath", 1.0) != 1.0: o["Breath to hold it"] = "x %s" % _n(I.breath)
		o["Bare arms stop"] = "%d in 100" % roundi(100.0 - Fight.THROUGH.bare * 100.0)
	if I.has("wear"): o["Off every blow"] = "%d in 100" % roundi(I.wear * 100.0)
	if I.get("gear") == "neck" and I.has("hp"): o["Health"] = "+%s, always" % _n(I.hp)
	if I.get("gear") == "neck" and I.has("st"): o["Breath"] = "+%s, always" % _n(I.st)
	if Garb.PIECE.get(it, {}).has("helm"): o["Turns aside"] = "one blow in %d" % roundi(1.0 / Garb.TURNS)
	if I.has("firm"): o["Light blows"] = "do not stop you"
	if I.has("warm"): o["Warmth"] = "a little" if I.warm < 0.7 else "good" if I.warm < 1.2 else "very good"
	if Garb.PIECE.get(it, {}).has("clinks"): o["Sneaking"] = "it is heard further"
	if I.has("food"):
		var F: Dictionary = I.food
		if F.get("heal"): o["Heals"] = _n(F.heal)
		for q: Array in Meals.rows(F): o[q[0]] = q[1]
		if F.get("for"): o["Lasts"] = long(RuneUtility.lasts(F["for"]))
		if Play.S.wait.get(it, 0.0) > 0.0: o["Again in"] = long(Play.S.wait[it])
		elif F.get("wait"): o["Again after"] = long(F.wait)
	return o

static func long(s: float) -> String:
	var n := ceili(s)
	if n < 60: return "%d s" % n
	return "%d min" % (n / 60) if n % 60 == 0 or n >= 600 else "%d min %d s" % [n / 60, n % 60]

## What is at work in him: a meal, or the berries of a rune.
static func buff(k: String) -> Dictionary:
	var b: Dictionary = Play.S.buffs[k]
	var rows := Meals.rows(b).map(func(q: Array) -> Array: return [q[0], q[1], ""])
	if b.t < 1e5: rows.append(["Left", long(b.t), ""])
	var name: String = Play.ITEM[b.it].n if b.has("it") else UiLook.first_up(k)
	var sub := "Your drink. The next takes its place" if k == "drink" else "Your meal. The next takes its place"
	if k == "berries":
		name = Runes.called("sugar")
		sub = "From the berries you picked"
	return {"name": b.get("name", name), "sub": b.get("sub", sub), "rows": rows, "now": ""}

# ---- drawn: words at the left, its number, and beside it that of what he has now ----

const LINE := 22.0

static func high(f: Dictionary) -> float:
	return f.rows.size() * LINE + (19.0 if f.now else 0.0)

## How wide it wants to be: [the words, its numbers, those of what he has now].
static func columns(f: Dictionary) -> Array:
	var w := [0.0, 0.0, UiLook.wide(f.now, 16, UiLook.italic) if f.now else 0.0]
	for r: Array in f.rows:
		w[0] = maxf(w[0], UiLook.wide(r[0], 18))
		w[1] = maxf(w[1], UiLook.wide(r[1], 18, UiLook.bold))
		w[2] = maxf(w[2], UiLook.wide(r[2], 18, UiLook.medium))
	return w

## The rows from y down, between x and x + w.
static func draw(c: CanvasItem, f: Dictionary, x: float, y: float, w: float) -> void:
	var C := columns(f)
	var end := x + w
	var its: float = end - (C[2] + 18.0 if f.now else 0.0)
	if f.now:
		y += 19.0
		UiLook.write(c, f.now, Vector2(end, y - 3.0), 16, UiLook.SOFT, UiLook.italic, 1.0)
		c.draw_line(Vector2(end - C[2] - 4.0, y + 3.0), Vector2(end, y + 3.0), Color(UiLook.SOFT, 0.45), 1.0, true)
	for i in f.rows.size():
		var r: Array = f.rows[i]
		y += LINE
		UiLook.write(c, r[0], Vector2(x, y - 5.0), 18, UiLook.SOFT)
		var a := x + UiLook.wide(r[0], 18) + 7.0
		var b: float = its - UiLook.wide(r[1], 18, UiLook.bold) - 7.0
		while a < b:      # the eye is led over, as in an old book of accounts
			c.draw_circle(Vector2(a, y - 6.0), 0.8, Color(UiLook.SOFT, 0.5))
			a += 6.0
		UiLook.write(c, r[1], Vector2(its, y - 5.0), 18, UiLook.INK, UiLook.bold, 1.0)
		if r[2]: UiLook.write(c, r[2], Vector2(end, y - 5.0), 18, UiLook.SOFT, UiLook.medium, 1.0)
