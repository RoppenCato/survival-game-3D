class_name UiFeat
extends RefCounted
## An achievement on the glass: the plaque when one is won, and the small sign at the foot of the picture when one has begun. In the book: src/ui/book.gd. What they are: src/feats.gd.

## One has begun: a word low at the left, where new things to make are told of.
static func sign_(q: Dictionary, n: int) -> void:
	UI.made_news.append({"title": "%s  %d of %d" % [q.goal, n, Feats.need(q.id)] if not q.has("ticks") else q.goal, "over": "AN ACHIEVEMENT", "its": [], "feat": q.id, "done": false, "age": 0.0, "long": 4.2, "of": []})
	UI.moving = true

## A save from before there were any has reached some of them already: said once.
static func told(n: int) -> void:
	UI.made_news.append({"title": "%d reached already" % n if n > 1 else "One reached already", "over": "ACHIEVEMENTS", "its": [], "feat": "", "done": false, "age": 0.0, "long": 5.0, "of": []})
	UI.moving = true

## One is won.
static func plaque(q: Dictionary) -> void:
	UI.quest_news.append({"title": q.name, "feat": q.id, "done": true, "gifts": q.gift.what.map(func(t: String) -> Dictionary: return {"t": t}), "age": 0.0, "long": 5.6})
	UI.moving = true
