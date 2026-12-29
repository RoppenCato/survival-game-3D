extends "res://tests/play1.gd"
## Chapter 2's thread from end to end in words only:   sh tools/run.sh bot=ch2_words
## Each talk is held in its order with somebody who need not stand there; what a raid, a killing or a find would do is said to have been done. Every quest must open, end and give its gift.

func say(n: String, water: String, times := 1) -> void:
	var was := Waters.now
	Waters.now = water
	for i in times:
		var w: Array = Ch2.words({"n": n, "role": str(Ch2.who(n).get("calling", ""))})
		want(w.size() == 2 and not w[0].is_empty(), "%s has something to say" % n)
		if w.size() < 2: continue
		for s: String in w[0]: want(not s.begins_with("(") and not s.contains("{"), "%s: %s" % [n, s])
		var then: Callable = w[1]
		if then.is_valid() and then.get_method() != "open": then.call()
	Quests.look()
	Waters.now = was

func at_home() -> void:
	var w: Variant = Ch2.arnor()
	want(w != null, "Arnor has a word about it")
	if w and w[1].is_valid(): w[1].call()
	Quests.look()

func is_(id: String, s: String) -> void: want(Quests._state("quest." + id) == s, "quest %s is %s (it is '%s')" % [id, s, Quests._state("quest." + id)])

func play() -> void:
	Play.chapter_one()
	await step(5)
	await idle(3.0)
	Ch2.behind()
	Quests.look(true)
	Ch1.c().arnor = 3
	is_("south", "open")
	Play.did("landed:akkerey")
	Play.did("seen:steinborg")
	is_("south", "done")
	is_("jarl", "open")
	say("Ubbe", "south", 4)
	say("Onund", "south")
	is_("jarl", "done")
	is_("raid", "open")
	say("Onund", "south", 3)
	at_home()
	is_("keys", "open")
	Raid.raided("skarvik")
	say("Onund", "south")
	want(Play.count("thorgunnaKeys") == 1, "Onund gives the keys")
	say("Onund", "south")
	is_("raid", "done")
	is_("men", "open")
	is_("north", "open")
	at_home()
	is_("keys", "done")
	for id in ["alderholt", "skarvik"]:
		Raid.raided(id)
		say("Onund", "south")
	for n in ["Tove", "Knut", "Godwin", "Alfric", "Rane", "Father Osric", "Osric", "Gyda", "Skjalm", "Estrid", "Bodil", "Eadric", "Palne"]:
		if Ch2.who(n): say(n, "south", 5)
	is_("alfric", "open")
	is_("yard", "open")
	is_("bell", "open")
	want(Play.count("bell") == 1, "Osric gives the bell")
	Play.did("launched")
	say("Rane", "south")
	is_("yard", "done")
	Play.did("landed:kaldey")
	Play.did("seen:skuggaby")
	say("Grima", "north")
	is_("north", "done")
	say("Grima", "north")
	is_("bell", "done")
	say("Grima", "north")
	say("Mosa", "north", 2)
	is_("apple", "open")
	Play.give("apple", 1)
	say("Mosa", "north")
	is_("apple", "done")
	is_("copper", "open")
	at_home()
	Play.did("forged")
	is_("copper", "done")
	at_home()
	say("Mosa", "north", 2)
	is_("lodger", "open")
	Play.did("killed:brute")
	say("Mosa", "north")
	is_("lodger", "done")
	say("Grima", "north")
	is_("hill", "open")
	Play.did("killed:thurs")
	is_("hill", "done")
	say("Grima", "north", 2)
	for n in ["Stokk", "Kvist", "Grastein", "Olvir", "Skeggi", "Bard", "Oddny", "Snaefrid"]: say(n, "north", 6)
	Play.did("seen:vrakey")
	say("Alfric", "south")
	is_("alfric", "done")
	is_("cairn", "open")
	Play.did("rune:world")
	is_("cairn", "done")
	for q: Dictionary in Quests.all():
		if int(q.chapter) == 2: want(Quests._state(q.id) != "", "%s has opened" % q.id)
	want(Quests._state("quest.men") != "", "his fellows are asked for")
