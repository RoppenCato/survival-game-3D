extends "res://tests/bot.gd"
## Every house of home water's villages by itself, with all that stands in it and on it, for the maker of waters to set down elsewhere (tools/world/water.py):
##   sh tools/run.sh bot=houses_out        writes assets/world/houses.json.gz. Run again only when home water's houses have changed.
## All places are from the middle of its lot, heights from its floor; its door looks south, as it did.

const NOT := ["rock", "boulder", "looseStone", "branch", "flint", "driftwood", "stump", "mushrooms", "kelpHeap", "cliff", "cairn", "varde", "bFence", "bPier", "trailStone", "fallenTree", "flower_", "wildHerbs", "tallGrass", "grassSheaf"]
const OUT := 1.4          ## metres outside its walls that still belong to it

func play() -> void:
	var h := Data.home()
	var lots := []
	for i in h.v_doors.size():
		var d: Dictionary = h.v_doors[i]
		var L: Dictionary = d.lot
		var o := {"id": L.id, "what": L.what, "w": L.w, "d": L.d, "m": L.m, "big": L.big, "from": "%s, %.0f %.0f" % [Village.place_at(d.x, d.z, 200.0).name, L.x, L.z], "win": [], "door": _at(L, d),
			"things": [], "walls": [], "solids": [], "rooms": [], "slabs": [], "seats": [], "beds": [], "lamps": [], "shafts": [], "smokes": [], "fires": [], "benches": [], "tables": [], "chests": [], "use": [], "roofs": [], "leaf": -1}
		if L.get("win"): for q in L.win: o.win.append([q[0] - L.x, q[1] - L.z])
		lots.append([L, o, Rect2(L.x - L.w / 2.0, L.z - L.d / 2.0, L.w, L.d), i])
	var whose := func(x: float, z: float, far: float) -> Variant:
		var best = null
		for q in lots:
			var r: Rect2 = q[2]
			var e := Vector2(maxf(r.position.x - x, x - r.end.x), maxf(r.position.y - z, z - r.end.y)).max(Vector2.ZERO).length()
			if e < far:
				far = e
				best = q
		return best
	var index := {}
	for g in Things.kind_of.size():
		var k: Things.Kind = Things._list[Things.kind_of[g]]
		if k.leafy or k.tree or NOT.any(func(n): return k.name.begins_with(n)): continue
		var at := Things.xf(g)
		var q = whose.call(at.origin.x, at.origin.z, OUT)
		if q == null or absf(at.origin.y - q[0].y - 5.0) > 8.0: continue
		var row := [k.name]
		for c in 9: row.append(snappedf(at.basis[c / 3][c % 3], 0.0001))
		for c in [at.origin.x - q[0].x, at.origin.y - q[0].y, at.origin.z - q[0].z, Things.raw[g * 16 + 12], Things.raw[g * 16 + 13], Things.raw[g * 16 + 14], float(Things.off[g] & 1)]: row.append(snappedf(c, 0.0001))
		index[g] = [q, q[1].things.size()]
		if k.name == "bLeaf_1" and g - k.first == q[3]: q[1].leaf = q[1].things.size()
		q[1].things.append(row)
	for k: int in Things._cells: for s: Array in Things._cells[k]:
		var g := Things.index(s[5], int(s[6])) if s.size() > 6 else -1
		if g >= 0 and not index.has(g): continue
		var q = index[g][0] if g >= 0 else whose.call(s[0], s[1], 0.6)
		if q == null or s.size() > 5 and g < 0: continue
		q[1].solids.append([snappedf(s[0] - q[0].x, 0.001), snappedf(s[1] - q[0].z, 0.001), s[2], snappedf(s[3] - q[0].y, 0.001), s[4] if s[4] < -90.0 else snappedf(s[4] - q[0].y, 0.001), index[g][1] if g >= 0 else -1])
	for w: Array in h.walls:
		var q = whose.call((w[0] + w[2]) / 2.0, (w[1] + w[3]) / 2.0, 0.6)
		if q and not w[7]: q[1].walls.append([w[0] - q[0].x, w[1] - q[0].z, w[2] - q[0].x, w[3] - q[0].z, w[4], w[5] - q[0].y, w[6] - q[0].y, w[7]])
	for r: Dictionary in Houses.rooms:
		var q = whose.call((r.x0 + r.x1) / 2.0, (r.z0 + r.z1) / 2.0, 0.1)
		if q == null or not r.get("lot"): continue
		var o := {"along": r.along, "y": r.y - q[0].y, "eave": r.eave - q[0].y, "ridge": r.ridge - q[0].y, "loft": _box(q[0], r.loft) if r.get("loft") else null}
		o.merge(_box(q[0], r))
		o.y = r.y - q[0].y
		q[1].rooms.append(o)
	for s: Dictionary in h.slabs:
		var q = whose.call((s.x0 + s.x1) / 2.0, (s.z0 + s.z1) / 2.0, 0.3)
		if q == null: continue
		var o := s.duplicate()
		o.merge(_box(q[0], s), true)
		q[1].slabs.append(o)
	for n in [["seats", "v_seats"], ["beds", "v_beds"], ["lamps", "lamps"], ["shafts", "shafts"], ["smokes", "smokes"], ["fires", "v_fires"], ["benches", "benches"], ["tables", "tables"], ["chests", "chests"], ["use", "v_things"]]:
		for d: Dictionary in h[n[1]]:
			var q = whose.call(d.x, d.z, 0.3)
			if q and (n[0] != "use" or not d.get("y")): q[1][n[0]].append(_at(q[0], d))
	for r: Array in h.roofs:
		var q = whose.call(r[0], r[1], 0.3)
		if q: q[1].roofs.append([r[0] - q[0].x, r[1] - q[0].z, r[2], r[3], r[4]])
	for q in lots: say("%s of %s: %d things, %d walls, %d solids, %d rooms, %d slabs, leaf %d, %d fires, %d beds, %d seats, %d lamps, %d shafts, %d smokes" % [q[1].id, q[1].from, q[1].things.size(), q[1].walls.size(), q[1].solids.size(), q[1].rooms.size(), q[1].slabs.size(), q[1].leaf,
		q[1].fires.size(), q[1].beds.size(), q[1].seats.size(), q[1].lamps.size(), q[1].shafts.size(), q[1].smokes.size()])
	want(lots.all(func(q): return q[1].leaf >= 0 and q[1].rooms.size() == 1 and q[1].walls.size() >= 4), "every house has its door, its room and its walls")
	var f := FileAccess.open(ProjectSettings.globalize_path("res://").path_join("../assets/world/houses.json.gz"), FileAccess.WRITE)
	f.store_buffer(JSON.stringify(lots.map(func(q): return q[1])).to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP))
	f.close()

## A place from the middle of a lot.
func _at(L: Dictionary, d: Dictionary) -> Dictionary:
	var o := d.duplicate()
	o.x = d.x - L.x
	o.z = d.z - L.z
	if d.has("y"): o.y = d.y - L.y
	if d.has("top"): o.top = d.top - L.y
	for k in ["lot", "l", "id"]: o.erase(k)
	return o

func _box(L: Dictionary, r: Dictionary) -> Dictionary:
	var o := {"x0": r.x0 - L.x, "x1": r.x1 - L.x, "z0": r.z0 - L.z, "z1": r.z1 - L.z}
	if r.has("y"): o.y = r.y - L.y
	return o
