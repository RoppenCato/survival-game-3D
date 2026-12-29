extends RaidBot
## Barred doors (src/ways_in.gd), the people (src/raid_folk.gd) and those who sleep:  sh tools/run.sh ground=raid place=skarvik bot=raid_doors
func play() -> void:
	var net: Net = Wits.net
	say("men %d, people %d, bars %d" % [Raid.fighters().size(), Raid.men.size() - Raid.fighters().size(), WaysIn.bars.size()])
	want(Raid.fighters().size() == 3 and Raid.men.size() == 6, "three men and three others live there")
	# a locked storehouse: nobody walks in, the axe opens it
	var b: Variant = WaysIn.bars.filter(func(q: Dictionary) -> bool: return q.kind == "lock")[0]
	var before := WaysIn.by(b, 0.0, 1.0)
	var within := WaysIn.by(b, 0.0, -1.6)
	want(net.path(before, within).is_empty(), "the way in is shut")
	for m: RaidMen in Raid.men.duplicate(): Beasts.gone(m.b)      # alone for this
	tp(before.x, before.y, b.x, b.z)
	key(KEY_W, true)
	await secs(1.2)
	key(KEY_W, false)
	want(WaysIn.out_of(b, h().p.x, h().p.z) > 0.2, "and it stops him: %.2f" % WaysIn.out_of(b, h().p.x, h().p.z))
	Play.S.slots[0] = {"it": "stoneAxe", "n": 1}
	Play.S.away = false
	Play.use(0)
	Play.wear()
	await secs(0.6)
	var n := 0
	while not b.off and n < 30:
		look(b.x, b.z)
		Fight.swing()
		await secs(0.75)
		n += 1
		if n == 4 or n == 8: await pic("door%d" % n, {"dist": 3.4})
	say("the axe took %d blows" % n)
	want(b.off and n >= 7 and n <= 14, "the axe opens it in %d blows" % n)
	await secs(0.5)
	await pic("door_open", {"dist": 4.0})
	want(not net.path(before, within).is_empty(), "the way in is open")
	want(await go(within.x, within.y, 0.8), "and he walks in")
	# one in a barred house comes out
	var c: Dictionary = WaysIn.bar(g.x - 12.0, g.y - 7.0)
	var in_ := WaysIn.by(c, 0.0, -2.2)
	var q := net.near(in_.x, in_.y, 2.0)
	var man := Raid.man("axeman", net.place(q).x, net.place(q).y, {})
	man.spot = Vector2(g.x + 4.0, g.y + 3.0)
	man.rouse_him(false)
	await secs(9.0)
	want(c.off and WaysIn.out_of(c, man.b.p.x, man.b.p.z) > 0.0, "who is in a barred house lifts the bar and comes out: %s, %.1f" % [c.off, WaysIn.out_of(c, man.b.p.x, man.b.p.z)])
	Beasts.gone(man.b)
	# he works the bar up with a blade, heard by nobody ten metres off
	c = WaysIn.bar(g.x - 12.0, g.y - 7.0)
	Play.S.slots[0] = {"it": "ironSword", "n": 1}
	Play.wear()
	var off_ := WaysIn.by(c, 9.0, 3.0)
	man = Raid.man("farmer", off_.x, off_.y, {"face": float(c.a) + PI / 2.0})
	var by := WaysIn.by(c, 0.0, 0.9)
	tp(by.x, by.y, c.x, c.z)
	await secs(0.5)
	await use("Work the bar up")
	await secs(3.6)
	want(c.off, "the bar comes up in silence")
	want(man.mood == "calm", "and nobody has heard it: " + man.mood)
	Beasts.gone(man.b)
	# somebody runs home and bars the door
	tp(g.x + 4.0, g.y + 30.0, g.x, g.y)
	var w := Raid.folk(g.x + 20.0, g.y + 9.0, {"woman": true, "temper": "home", "i": 1})
	w.spot = Vector2(h().p.x, h().p.z)
	w.rouse_him(true)
	await secs(9.0)
	want(w.door.held == "bar" and Houses.room_at(w.b.p.x, w.b.p.z) != null, "she is in her house and the bar is down: '%s'" % w.door.held)
	# he breaks in to her
	var hers: Variant = WaysIn.of_room(w.b.p.x, w.b.p.z)
	if hers != null:
		var out_ := WaysIn.by(hers, 0.0, 1.0)
		WaysIn.beat(hers, 99.0, Vector3(out_.x, hers.y, out_.y))
		tp(out_.x, out_.y, hers.x, hers.z)
		await trek(Vector2(w.b.p.x, w.b.p.z), 1.9)
		await secs(1.0)
		look(w.b.p.x, w.b.p.z)
		await secs(0.4)
		await pic("begs", {"dist": 3.0})
		want(w.begging > 0.0 or w.temper == "away", "she begs for herself: %.1f" % w.begging)
	# asleep in a bed
	var s := Raid.man("axeman", g.x - 10.6, g.y - 15.8, {"asleep": true})
	want(s.bed != null, "he has a bed")
	var side := RaidSite._free(Vector2(s.b.p.x, s.b.p.z), 3.0)
	tp(side.x, side.y, s.b.p.x, s.b.p.z)
	await secs(1.0)
	await pic("asleep", {"dist": 3.2, "pitch": 0.5})
	want(s.mood == "asleep" and s.b.p.y > Land.height(s.b.p.x, s.b.p.z) + 0.4, "he lies in it")
	s.rouse_him(true)
	await secs(0.5)
	want(net.is_free(s.b.p.x, s.b.p.z), "and stands beside it when he is woken")
	await secs(0.8)
	await pic("woken", {"dist": 4.0})
