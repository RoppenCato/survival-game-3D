extends "res://tests/apart_test.gd"
## Pictures: a rare thing's card, its pocket and its word when it is taken up; the steps of a beast in the book; Food and Drink over the fire; the sack of six:   sh tools/run.sh bot=rare_look out=C:/folder

func play() -> void:
	Play.chapter_one()
	Play.S.seen.builds = 1
	await step(5)
	await idle(6.0)
	Play.S.day.t = 11.0
	_none()
	for i in 10: Play.S.slots[i] = [{"it": "woodSword", "n": 1}, {"it": "tuskDagger", "n": 1}, {"it": "bow", "n": 1}, null, null, null, {"it": "tusk", "n": 2}, {"it": "wolfFang", "n": 1}, {"it": "heartBone", "n": 1}, {"it": "leather", "n": 7}][i]
	for q: Array in [["clothSack", 1], ["beltPouch", 1]]: Play.give(q[0], q[1], true)
	for i in range(23, -1, -1): if Play.S.slots[i] and Satchels.holds(Play.S.slots[i].it): Satchels.hang(i)
	Play.S.slots[25] = {"it": "apple", "n": 3}
	tap(KEY_TAB)
	await secs(0.6)
	for q: Array in [["bag", 6, "tusk"], ["bag", 1, "dagger"], ["bag", 9, "leather"]]:
		_mouse(_cell(q[0], q[1]))
		await secs(0.3)
		await pic("tip_" + q[2])
	tap(KEY_TAB)
	await secs(0.4)
	# taken up
	UI.toasts = []
	for q: Array in [["boarMeat", 4], ["leather", 4], ["sinew", 2]]: Play.give(q[0], q[1])
	await secs(0.5)
	Play.give("tusk", 1)
	await secs(0.5)
	await pic("news")
	# the steps
	Play.did("butchered:boar", 31)
	Play.did("butchered:deer", 3)
	await secs(0.6)
	await pic("plaque")
	UI.quest_news = []
	UI.made_news = []
	UI.open("book", "feats")
	await secs(0.6)
	UI.it.panels.book._on.feats = "boar"
	UI.it.panels.book.refresh()
	await secs(0.5)
	await pic("book")
	Play.did("field:boar", 230)
	UI.it.panels.book.refresh()
	await secs(0.5)
	await pic("book_won")
	UI.shut()
	await secs(0.3)
	# over the fire
	for d: String in ["d_boarStew", "d_smokedFish", "d_leafRoast", "d_angelicaBroth", "l_fish"]: Play.S.held[d] = 1
	for it: String in ["berries", "boarMeat", "venison", "fish", "roseroot", "mushroom", "salt", "angelica"]: Play.give(it, 6, true)
	var f: Dictionary = Play.fires()[0]
	tp(f.x + 1.2, f.z + 0.6, f.x, f.z)
	await secs(0.6)
	Cooking.open(f.id)
	await secs(0.6)
	await pic("food")
	var M: UiMaking = UI.it.panels.bag.making
	want(M._rows.keys().all(func(it: String) -> bool: return not Meals.drinks(it)), "food only: %s" % [M._rows.keys()])
	M._courses[1].pressed.emit()
	await secs(0.4)
	want(not M._rows.is_empty() and M._rows.keys().all(func(it: String) -> bool: return Meals.drinks(it)), "drinks only: %s" % [M._rows.keys()])
	await pic("drink")
