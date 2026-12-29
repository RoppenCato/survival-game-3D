extends Bot
## Who may join him, and who is his (src/hird.gd):  sh tools/run.sh bot=hird_test
func play() -> void:
	Play.S.did = {}
	Play.S.hird = {}
	Play.S.raids = {}
	var L: Array = Text.file("waters").get("fellows", [])
	want(L.size() == 12 and L.all(func(f: Dictionary) -> bool: return Hird.HOW.has(f.id) and f.lines.size() > 0), "all twelve have a way to be won and something to say")
	want(Hird.words("nobody") == [], "nobody has nothing to say")
	var w := Hird.words("sven")
	want(w.size() == 2 and w[0].size() == 2 and w[1].is_valid(), "Sven has only to be asked")
	w[1].call()
	want(Hird.has("sven") and Hird.all() == ["sven"] and Hird.words("sven") == [], "and is his from then on")
	want(not Hird.near("sven", 1e6) and Hird.along() == [], "but not with him before he has a body here")
	want(not Hird.words("wilfred")[1].is_valid(), "Wilfred still has his bell")
	Hird.join("wilfred")
	want(not Hird.has("wilfred"), "and cannot be taken before his time")
	Raid.raided("kirkholm")
	want(Quests.met("raided:kirkholm") and Quests.met("raided:any") and not Quests.met("raided:skarvik"), "a raid is known by its place")
	Hird.words("wilfred")[1].call()
	Hird.join("dunstan")
	want(Hird.all() == ["sven", "wilfred", "dunstan"], "three, in the order they came")
	Play.take_over(JSON.parse_string(JSON.stringify(Play.S)))
	want(Hird.all().size() == 3 and int(Play.S.raids.kirkholm.n) == 1, "a save keeps them, and what he has raided")
	Hird.lose("sven")
	want(not Hird.has("sven") and Hird.words("sven") == [] and Hird.all().size() == 2, "one who is lost does not come back")
	Play.take_over({"v": 2, "name": "Old"})
	want(Hird.all() == [], "a save from before there were any has none")
	# what each says until his time has come (Lorne, LD's "wait"), and the two who are won by a deed
	Play.S.did = {}
	Play.S.hird = {}
	for f: Dictionary in L:
		if f.has("wait") and f.id != "tola": want(Hird.words(f.id)[0] == [f.wait] and not Hird.words(f.id)[1].is_valid(), "%s says why not yet: %s" % [f.name, f.wait])
	Play.did("task:sildevik")
	want(Hird.words("vagn")[1].is_valid(), "Vagn comes after a service at Sildevik")
	Raid.men = []
	var w2 := Hird.words("tola")
	want(w2[1].is_valid(), "with nobody looking Tola can be cut loose")
	w2[1].call()
	want(Hird.has("tola") and Play.S.did.has("freed:tola"), "and comes along at once")
