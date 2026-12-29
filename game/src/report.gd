class_name Report
extends RefCounted
## What Robin finds while playing, told to the game itself (Robin, 2026-12-29: "just press a key ... and it would recordd my voice and transcribe it? And also take screenshots").
## N begins, N ends. The voice, pictures from before and meanwhile, where he stands, what he did, the faults the game has had and the save go into a folder of
## their own; Whisper writes the voice out on this computer (tools/words.cmd). Nothing of it leaves the computer, and the microphone is open between the two presses
## and while it is tried on the page, never else. `python tools/reports.py` reads them; docs/state/reports.md says how all of it goes.
##   Report.turn()        begins one, or ends the one that is being spoken
##   Report.key(e)        a key or a button has been pressed
##   Report.tick(real)    once a frame, whatever is open

const SMALL := 540                ## how high the pictures from before and meanwhile are
const BEFORE := 8                 ## so many of them are kept, one a second
const MEANWHILE := 2.5            ## seconds between two while he speaks
const TRAIL := 60                 ## so many moments of what he did, four a second
const LONG := 180.0               ## and nobody speaks longer than this
const DEAF := 0.006               ## as loud as the noise of a microphone nobody speaks into
const NAMES := "Skargard. Arnor, Aslak, Hallveig, Gamli, Jorunn, Hogni, Ormr, Eadric, Onund, Grima, Gyda, Osric, Rane, Skuli, Skuggaby, Steinborg, Vesterborg, Havrestad, Skarvik, Kirkholm, Saltvik, Tangholm, Thorgunnastad, the steading, blot, runes, karve, knarr, tussar, thurs, Trollvinir, workbench, claim stone, shield, throwing axe."

static var now := {}              ## the one being spoken: {at: its folder, t, loud: the loudest yet, level, n: pictures, f: the voice's file, frames, d: what is written of it}
static var trying := 0.0          ## the page tries the microphone so many seconds yet
static var level := 0.0           ## how loud it is just now, 0 to 1
static var told := {}             ## what the glass says of it: {x, t: seconds left}
static var feed := PackedVector2Array()      ## a voice for the tests: never the microphone of whoever sits there
static var feeds := false
static var _open := false
static var _trail: Array = []
static var _keys: Array = []
static var _pics: Array = []      ## {t, w, h, b}
static var _since := 0.0
static var _next := 0.0
static var _worst := 0.0
static var _clock := 0.0
static var _glass: SubViewport
static var _ear: Ear
static var _line: Array = []      ## folders whose voice waits to be written out
static var _writes := {}          ## {at, pid, t}
static var _asked := false

## Every fault the engine or a script tells of, whoever makes it and on whatever thread.
class Ear extends Logger:
	var lock := Mutex.new()
	var list: Array = []
	var known := {}
	var fresh: Array = []
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _notify: bool, type: int, back: Array[ScriptBacktrace]) -> void:
		if type == 1: return      # a warning
		var where := "%s:%d %s" % [file, line, function]
		for b in back:
			if b.get_frame_count() > 0:
				where = "%s:%d %s" % [b.get_frame_file(0), b.get_frame_line(0), b.get_frame_function(0)]
				break
		var what := rationale if rationale else code
		lock.lock()
		var id := where + what
		if known.has(id): known[id].n += 1
		elif known.size() < 200:
			known[id] = {"what": what, "where": where, "n": 1, "t": Report._clock}
			list.append(known[id])
			fresh.append(known[id])
		lock.unlock()

# ---------------------------------------------------------------- where it all lies

## Beside the game while it is being made (reports/, not in git), in his own folder when it is a game by itself.
static func folder() -> String:
	if Main.it.args.has("reports"): return str(Main.it.args.reports)
	if Main.it.args.has("quiet"): return "user://trial_reports"
	var by := ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
	return by.path_join("reports") if DirAccess.dir_exists_absolute(by.path_join("tools")) else "user://reports"

static func whisper() -> String:
	var by := ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
	for q: String in [by, "C:/dev/SG 3D"]:
		if FileAccess.file_exists(q.path_join("engine/whisper/bin/Release/whisper-cli.exe")): return q.path_join("engine/whisper")
	return ""

## All there are, the newest first: {at, d}.
static func all() -> Array:
	var L := []
	var dir := folder()
	var names := Array(DirAccess.get_directories_at(dir)) if DirAccess.dir_exists_absolute(dir) else []
	names.sort()
	names.reverse()
	for n: String in names:
		var d := read(dir.path_join(n))
		if d: L.append({"at": dir.path_join(n), "d": d})
	return L

static func read(at: String) -> Dictionary:
	var f := at.path_join("report.json")
	if not FileAccess.file_exists(f): return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(f))
	return d if d is Dictionary else {}

static func write(at: String, d: Dictionary) -> void:
	var f := FileAccess.open(at.path_join("report.json.new"), FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify(d, "\t", false))
	f.close()
	DirAccess.rename_absolute(at.path_join("report.json.new"), at.path_join("report.json"))

## What Robin says of one on the page: "good" (it is right now), "again" (not yet).
static func mark(at: String, state: String) -> void:
	var d := read(at)
	if d.is_empty(): return
	d.state = state
	write(at, d)

static func throw_away(at: String) -> void:
	if not at.begins_with(folder()) or not FileAccess.file_exists(at.path_join("report.json")): return
	_line.erase(at)
	for f in DirAccess.get_files_at(at): DirAccess.remove_absolute(at.path_join(f))
	DirAccess.remove_absolute(at)

# ---------------------------------------------------------------- the microphone

static func mics() -> PackedStringArray: return AudioServer.get_input_device_list()

static func choose(mic: String) -> void:
	UI.choices.mic = mic
	var was := _open
	_shut()
	if was: _listen()

static func try_it() -> void:
	trying = 12.0
	_listen()

static func _listen() -> void:
	if _open: return
	_open = true
	if feeds: return
	var mic: String = UI.choices.get("mic", "Default")
	AudioServer.input_device = mic if mic in mics() else "Default"
	if AudioServer.set_input_device_active(true) != OK: told = {"x": "That microphone cannot be opened. Esc, Reports: choose another", "t": 6.0}

static func _shut() -> void:
	if _open and not feeds: AudioServer.set_input_device_active(false)
	_open = false
	level = 0.0

static func _rate() -> int: return 22050 if feeds else int(AudioServer.get_input_mix_rate()) if AudioServer.get_input_mix_rate() > 0.0 else int(AudioServer.get_mix_rate())

static func _heard(dt: float) -> PackedVector2Array:
	if not feeds:
		var n := AudioServer.get_input_frames_available()
		return AudioServer.get_input_frames(n) if n > 0 else PackedVector2Array()
	var n := mini(feed.size(), int(dt * 22050.0))
	var L := feed.slice(0, n)
	feed = feed.slice(n)
	return L

## What has come in since the last frame: how loud it is, and into the file.
static func _hear(dt: float) -> void:
	var L := _heard(dt)
	var top := 0.0
	var b := PackedByteArray()
	if now: b.resize(L.size() * 2)
	for i in L.size():
		var x := (L[i].x + L[i].y) * 0.5
		top = maxf(top, absf(x))
		if now: b.encode_s16(i * 2, int(clampf(x, -1.0, 1.0) * 32767.0))
	level = maxf(top, level - dt * 1.6)
	if now.is_empty() or now.get("f") == null: return
	now.loud = maxf(now.loud, top)
	if L.is_empty(): return
	var f: FileAccess = now.f
	f.seek_end()
	f.store_buffer(b)
	now.frames += L.size()
	if now.t >= now.kept + 1.0:      # so that what he has said is there even if the game falls over
		now.kept = now.t
		_head(f, now.frames)
		f.flush()

static func _head(f: FileAccess, frames: int) -> void:
	var r := _rate()
	f.seek(0)
	f.store_string("RIFF")
	f.store_32(36 + frames * 2)
	f.store_string("WAVEfmt ")
	f.store_32(16)
	f.store_16(1)
	f.store_16(1)
	f.store_32(r)
	f.store_32(r * 2)
	f.store_16(2)
	f.store_16(16)
	f.store_string("data")
	f.store_32(frames * 2)

# ---------------------------------------------------------------- begun and ended

static func turn() -> void:
	if now: _end()
	else: _begin()

static func _begin() -> void:
	var name_ := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var at := folder().path_join(name_)
	if DirAccess.make_dir_recursive_absolute(at) != OK:
		told = {"x": "There is no place to keep it: %s" % folder(), "t": 6.0}
		return
	trying = 0.0
	var f := FileAccess.open(at.path_join("voice.wav"), FileAccess.WRITE_READ)
	now = {"at": at, "t": 0.0, "loud": 0.0, "n": 0, "f": f, "frames": 0, "kept": 0.0, "pic": 0.0, "d": _state()}
	now.d.merge({"id": name_, "state": "new", "words": null})
	_listen()
	if f: _head(f, 0)
	told = {}
	# what he saw before he pressed: the last seconds, the oldest first
	for i in _pics.size(): _keep(_pics[i], "before_%d" % (_pics.size() - i))
	_pics = []
	_whole("at")
	_write_save(at)
	write(at, now.d)

static func _end() -> void:
	var q := now
	_whole("end", q)
	q.d.seconds = snappedf(q.t, 0.1)
	q.d.loud = snappedf(q.loud, 0.001)
	q.d.after = _state(true)
	if q.f:
		_head(q.f, q.frames)
		q.f.close()
	q.f = null
	now = {}
	_shut()
	var deaf: bool = q.loud < DEAF
	if deaf: q.d.words = ""
	write(q.at, q.d)
	if deaf: told = {"x": "Kept, but the microphone heard nothing. Esc, Reports: choose another", "t": 8.0}
	else:
		told = {"x": "Kept. It is being written out", "t": 3.0}
		_line.append(q.at)

# ---------------------------------------------------------------- how it stands

static func _near() -> Array:
	var h: Hero = Main.it.hero
	var L := []
	for b: Foe in Beasts.list:
		if b.d < 40.0: L.append([snappedf(b.d, 0.1), "%s %s%s" % [b.k, b.st, "" if b.alive else " (dead)"], [snappedf(b.p.x, 0.1), snappedf(b.p.y, 0.1), snappedf(b.p.z, 0.1)], roundi(b.hp)])
	for q: Variant in Folk.list:
		if q.d < 14.0: L.append([snappedf(q.d, 0.1), str(q.n), [snappedf(q.x, 0.1), snappedf(q.y, 0.1), snappedf(q.z, 0.1)], str(q.st)])
	L.sort_custom(func(a: Array, c: Array) -> bool: return a[0] < c[0])
	return L.slice(0, 14)

static func _isle() -> String:
	var h: Hero = Main.it.hero
	if Cave.inside(): return "under the ground"
	var best := ""
	var m := 60.0
	for l: Dictionary in UiChart.isles:
		var d := Vector2(l.x - h.p.x, l.z - h.p.z).length() - float(l.r)
		if d < m and l.name:
			m = d
			best = l.name
	return best

## The whole of it at one moment, in plain data: enough to stand there again.
static func _state(short := false) -> Dictionary:
	var h: Hero = Main.it.hero
	var v: View = Main.it.view
	var S: Dictionary = Play.S
	var w: Variant = Play.what() if UI.is_open() == "" and not h.down else null
	var d := {"p": [snappedf(h.p.x, 0.01), snappedf(h.p.y, 0.01), snappedf(h.p.z, 0.01)], "yaw": snappedf(h.yaw, 0.001), "eye": [snappedf(v.yaw, 0.001), snappedf(v.pitch, 0.001), snappedf(v.want, 0.01)],
		"does": str(h.one.get("kind", h.one.get("act", ""))) if h.one else "", "E": w.label if w else "", "board": UI.is_open(), "near": _near()}
	if short: return d
	var g := OS.get_environment("SKARGARD_VERSION")
	d.merge({"when": Time.get_datetime_string_from_system(false, true), "water": Waters.now, "isle": _isle(), "ground": Grounds.kind, "arena": Arena.here, "raid": Raid.here,
		"day": int(S.day.n), "hour": snappedf(S.day.t, 0.01), "season": S.get("season", ""), "weather": Weather.kind, "hand": Fight.in_hand(), "gear": S.gear, "hp": roundi(S.hp), "st": roundi(S.st),
		"aboard": S.get("aboard", 0), "quest": S.get("follow", ""), "build": Main.it.hands.build, "fps": roundi(Engine.get_frames_per_second()), "worst": roundi(_worst),
		"size": [DisplayServer.window_get_size().x, DisplayServer.window_get_size().y], "version": g if g else _version(), "trail": _trail.duplicate(), "keys": _keys.duplicate(), "faults": _ear.list.slice(-20) if _ear else []})
	return d

## Which version of the game it is: the commit the folder stands on.
static func _version() -> String:
	var by := ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
	var head := FileAccess.get_file_as_string(by.path_join(".git/HEAD")).strip_edges()
	if not head.begins_with("ref: "): return head.left(8)
	var of := head.substr(5)
	var loose := by.path_join(".git").path_join(of)
	if FileAccess.file_exists(loose): return FileAccess.get_file_as_string(loose).left(8)
	for l in FileAccess.get_file_as_string(by.path_join(".git/packed-refs")).split("\n"): if l.ends_with(" " + of): return l.left(8)
	return ""

static func _write_save(at: String) -> void:
	if UI.is_open() == "title" or Main.it.hero.down: return
	Play.pack()
	var f := FileAccess.open(at.path_join("now.save"), FileAccess.WRITE)
	if f: f.store_string(var_to_str(Play.S))

# ---------------------------------------------------------------- pictures

static func _card() -> RenderingDevice: return RenderingServer.get_rendering_device()

static func _stage() -> void:
	if _glass != null and is_instance_valid(_glass): return
	_glass = SubViewport.new()
	_glass.disable_3d = true
	_glass.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var t := TextureRect.new()
	t.texture = Main.it.get_viewport().get_texture()
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glass.add_child(t)
	Main.it.add_child(_glass)

## A small one: drawn over by the card, and fetched when it is ready, so that no frame waits for it.
static func _little(then: Callable) -> void:
	if _card() == null: return
	_stage()
	var win := Vector2(Main.it.get_window().size)
	if win.y < 1.0: return
	_glass.size = Vector2i(roundi(SMALL * win.x / win.y / 4.0) * 4, SMALL)
	_glass.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	if is_instance_valid(_glass): _fetch(_glass.get_texture(), then)

static func _fetch(t: Texture2D, then: Callable) -> void:
	var rid := RenderingServer.texture_get_rd_texture(t.get_rid())
	if not rid.is_valid(): return
	var f := _card().texture_get_format(rid)
	if f.format != RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM and f.format != RenderingDevice.DATA_FORMAT_R8G8B8A8_SRGB: return
	var q := {"w": int(f.width), "h": int(f.height), "t": _clock}
	_card().texture_get_data_async(rid, 0, func(b: PackedByteArray) -> void:
		q.b = b
		then.call(q))

## The whole picture, as large as the screen.
static func _whole(name_: String, q := now) -> void:
	if _card() == null: return
	_fetch(Main.it.get_viewport().get_texture(), func(p: Dictionary) -> void: _keep(p, name_, q))

static func _keep(p: Dictionary, name_: String, q := now) -> void:
	if q.is_empty() or not p.has("b"): return
	var to: String = q.at.path_join(name_ + ".jpg")
	WorkerThreadPool.add_task(func() -> void:
		var i := Image.create_from_data(p.w, p.h, false, Image.FORMAT_RGBA8, p.b)
		i.convert(Image.FORMAT_RGB8)
		i.save_jpg(to, 0.88))

# ---------------------------------------------------------------- the voice as words

static func _write_out(dt: float) -> void:
	if _writes:
		_writes.t += dt
		if _writes.t < 0.5: return
		_writes.t = 0.0
		if OS.is_process_running(_writes.pid): return
		var at: String = _writes.at
		_writes = {}
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(at.path_join("words.json"))) if FileAccess.file_exists(at.path_join("words.json")) else null
		var d := read(at)
		if d.is_empty(): return
		var x := ""
		if j is Dictionary: for s: Dictionary in j.get("transcription", []): x += str(s.text)
		d.words = x.strip_edges()
		d.lang = j.get("result", {}).get("language", "") if j is Dictionary else ""
		d.written = j is Dictionary
		write(at, d)
		told = {"x": "Heard: “%s”" % (d.words if d.words.length() < 170 else d.words.left(168) + "…") if d.words else "Kept, but no words could be made out", "t": 7.0}
		UiReports.anew()
		return
	if _line.is_empty() or now: return
	var w := whisper()
	if w == "" or Main.it.args.has("nowords"):
		_line.clear()
		return
	var at: String = _line.pop_front()
	var by := ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
	var pid := OS.create_process("cmd.exe", ["/c", "call", by.path_join("tools/words.cmd").replace("/", "\\"), w.replace("/", "\\"), ProjectSettings.globalize_path(at).replace("/", "\\"), NAMES])
	if pid > 0: _writes = {"at": at, "pid": pid, "t": 0.0}

## Those of an earlier evening whose voice nobody has written out yet.
static func _left_over() -> void:
	for q: Dictionary in all():
		if q.d.get("words") == null and FileAccess.file_exists(q.at.path_join("voice.wav")): _line.append(q.at)      # also one that was cut short when the game was closed

# ---------------------------------------------------------------- once a frame

static func start() -> void:
	if _ear == null:
		_ear = Ear.new()
		OS.add_logger(_ear)
	if not _asked and not Main.it.args.has("quiet"): _left_over()
	_asked = true

static func key(e: InputEvent) -> void:
	if not e.is_pressed() or e.is_echo(): return
	var n := ""
	if e is InputEventKey: n = OS.get_keycode_string(e.physical_keycode)
	elif e is InputEventMouseButton: n = {1: "left", 2: "right", 3: "middle"}.get(e.button_index, "")
	if n == "": return
	_keys.append([snappedf(_clock, 0.01), n])
	if _keys.size() > 40: _keys.pop_front()

static func tick(dt: float) -> void:
	_clock += dt
	_worst = maxf(dt * 1000.0, _worst * (1.0 - minf(1.0, dt * 0.2)))
	_since += dt
	if _since >= 0.25 and Main.it.hero:
		_since = 0.0
		var h: Hero = Main.it.hero
		_trail.append([snappedf(_clock, 0.01), snappedf(h.p.x, 0.01), snappedf(h.p.y, 0.01), snappedf(h.p.z, 0.01), snappedf(h.yaw, 0.01), snappedf(Main.it.view.yaw, 0.01), roundi(Play.S.get("hp", 0.0)), roundi(dt * 1000.0)])
		if _trail.size() > TRAIL: _trail.pop_front()
	if _ear and _ear.fresh.size(): _own_faults()
	if told:
		told.t -= dt
		if told.t <= 0.0: told = {}
	if trying > 0.0:
		trying -= dt
		if trying <= 0.0 and now.is_empty(): _shut()
	if _open: _hear(dt)
	if now:
		now.t += dt
		now.pic += dt
		if now.pic >= MEANWHILE:
			now.pic = 0.0
			now.n += 1
			var q := now
			var n: int = now.n
			_little(func(p: Dictionary) -> void: _keep(p, "while_%02d" % n, q))
		if now.t > LONG: _end()
	else:
		_next -= dt
		if _next <= 0.0 and not Main.it.args.has("quiet") or _next <= 0.0 and feeds:
			_next = 1.0
			_little(func(p: Dictionary) -> void:
				if now: return
				_pics.append(p)
				if _pics.size() > BEFORE: _pics.pop_front())
	_write_out(dt)
	UiReports.step(dt)

## A fault the game itself has told of is noted down whether he says anything or not: once each evening, with where he was.
static func _own_faults() -> void:
	_ear.lock.lock()
	var L := _ear.fresh.duplicate()
	_ear.fresh.clear()
	_ear.lock.unlock()
	if Main.it.args.has("quiet") and not feeds: return
	DirAccess.make_dir_recursive_absolute(folder())
	var to := folder().path_join("faults.txt")
	var f := FileAccess.open(to, FileAccess.READ_WRITE) if FileAccess.file_exists(to) else FileAccess.open(to, FileAccess.WRITE)
	if f == null: return
	f.seek_end()
	var h: Hero = Main.it.hero
	for q: Dictionary in L: f.store_line("%s  %s  %s  | %s, %.1f %.1f %.1f, %s, in hand %s" % [Time.get_datetime_string_from_system(false, true), q.where, q.what, Waters.now, h.p.x if h else 0.0, h.p.y if h else 0.0, h.p.z if h else 0.0, _version(), Play.in_hand() if h else null])
