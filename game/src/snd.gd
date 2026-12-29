class_name Snd
extends Node
## Everything heard. Two whole sets lie in game/sounds: `old` (what the browser version played) and `new` (the studio's), each with an
## index.json; names.json has the words for the menu. How it works, and how Robin switches: docs/state/sound.md.
##
##   Snd.say("chop")                      a sound of the hero's own, how loud, how high
##   Snd.at("chop", where, 1.0, 1.0)      the same, heard from a place in the world
##   Snd.echo("chop", where, 0.5, 0.4, 2) the rock answers the one that last sounded from a place: the same recording again, softer and duller each time
##   Snd.bed("rainM", 0.6, 900.0)         a sound that goes on, until it is asked for at 0; duller under a roof
##   Snd.around({"trees": 0.8, ...})      what is round the hero: wind, leaves, sea, birds, crickets, fire, cave follow from it (src/ears.gd tells it)
##   Snd.step("sand", 0.9)                a footfall: grass sand wetsand rock gravel wood water snow mud
##   Snd.place("village")                 the music of a place, crossfaded; Snd.place("village", false) when he leaves it
##   Snd.rite(0.4)                        the rite's music, in layers that grow: 0 nearly nothing, 1 all of it, under 0 all gone at once (the stillness)
##   Snd.raid("storm", 0.7)               the raid's music: how far it has come (near, up, storm, ours, home, down), how hot it is; "won" and "lost" end it on the next bar, "" lets it go
##   Snd.often = 2                        how often music comes in the open: 0 now and then, 1 more often, 2 always (UI.choices.music; src/ears.gd tells it)
##   Snd.layer("rite.drums", 0.8, 4.0)    one of its layers by itself; layers of one group go round in step
##   Snd.quiet(0.1, 1.0)                  so much is left of the world's own sounds, in so many seconds; Snd.quiet(1.0, 4.0) gives them back
##   Snd.region = "south"                 which water he is in: home, south, north; its land, sea and villages have music of their own
##   Snd.pick, Snd.volume, Snd.choices()  what the menu shows and sets

const DIR := "res://sounds/"
const CFG := "user://settings.cfg"
const SETS := ["new", "old"]
## Where two places hold at once, the one further on is heard.
const PLACES := ["day", "dusk", "night", "mountain", "sea", "village", "cave", "deep", "rite", "raid", "fight", "title"]
## In another water a place has another name, and so its own music. What is not named here is as at home.
const REGIONS := {"south": {"day": "south", "dusk": "south_dusk", "sea": "south_sea", "village": "south_village"},
	"north": {"day": "north", "dusk": "north", "night": "north_night", "mountain": "north", "sea": "north_sea", "village": "skuggaby", "cave": "trolls"}}
const ELSEWHERE := ["south", "south_dusk", "south_sea", "south_village", "city", "north", "north_night", "north_sea", "skuggaby", "trolls"]      ## for the menu; `city` is held by its name, like a village
const CAVES := ["cave", "trolls"]
## Music when something is after him: off (Robin, 2026-12-28: "Skip combat music during combat"). What plays goes on, and where it is quiet it stays quiet. The songs are kept; `true` brings them back, in the menu too.
const FIGHT_MUSIC := false
const HANDS := 24      ## how many of his own sounds at once
const VOICES := 24     ## how many from places in the world
const SAME := 4        ## how many of one name at once
## How far off, in metres, a thing is still heard as if beside him; from there it sinks by half for each doubling. All others: 7. The newer sounds carry their own (`far` in the index).
const FAR := {"howl": 45.0, "geese": 90.0, "bolt": 60.0, "thunder": 90.0, "fall": 14.0, "crash": 14.0, "creaktree": 10.0, "bear": 13.0, "wolf": 12.0, "boar": 10.0, "deer": 14.0, "tell": 5.0, "tell_man": 5.0, "tell_wolf": 5.0, "tell_boar": 6.0, "tell_bear": 7.0, "crow": 45.0,
	"splash": 8.0, "arrow": 20.0, "stick_wood": 18.0, "stick_ground": 14.0, "stick_flesh": 18.0, "stick_shield": 18.0, "shield_stop": 14.0, "shield_break": 14.0, "leap_slam": 14.0, "cross_loose": 18.0, "bat": 10.0, "bats_burst": 12.0, "hit": 14.0, "tumble": 10.0, "trunkhit": 14.0, "cow": 12.0, "sheep": 9.0, "goat": 9.0, "hen": 4.0}
## The same sound under the name a builder gave it.
const ALSO := {"ship.beach": "ship_ground", "ship.creak": "ship_creak", "ship.furl": "sail_down", "ship.knock": "ship_bump", "ship.luff": "sail_flap", "ship.stroke": "oars_great", "ship_run": "hull_mid",
	"arms.helm": "hithelm", "arms.mail": "mail_step", "axe_caught": "axe_catch", "rune.axeback": "rune.homing.in"}
## And by the size of the ship he is aboard (small, mid, great; "": as ALSO has it), so that a faering's sail is not a longship's; the oars by how many pull.
const SIZED := {"ship.sail": ["ship.sail.small", "", "ship.sail.great"], "ship.furl": ["ship.furl.small", "", "ship.furl.great"], "ship.luff": ["ship.luff.small", "", "ship.luff.great"],
	"ship.crack": ["", "", "ship.crack.great"], "ship.creak": ["", "", "ship.creak.great"], "ship.beach": ["", "", "ship.beach.great"]}
const CREWS := {22: "ship.stroke.30", 11: "ship.stroke.16", 6: "ship.stroke.8", 0: "ship.stroke.4"}
## A rune's move has two moments under one name (RuneFx.sound): asked for again within so many seconds, it is what comes of it. The seal's is the water's or the land's.
const THEN := {"rune.hawk": ["rune.hawk.down", 4.0], "rune.ram": ["rune.ram.hit", 2.5], "rune.shadow": ["rune.shadow.cut", 14.0], "rune.pin": ["rune.pin.in", 7.0], "rune.rain": ["rune.rain.in", 7.0],
	"rune.homing": ["rune.homing.in", 7.0], "rune.fire": ["rune.fire.in", 7.0], "rune.line": ["rune.line.in", 7.0]}
var begun := {}
func _then(n: String) -> String:
	if n == "rune.seal": return n if env.swims else "rune.seal.slide"
	if not THEN.has(n): return n
	if now - begun.get(n, -99.0) < THEN[n][1]: return THEN[n][0]
	begun[n] = now
	return n
func _word(n: String) -> String:
	if n == "ship.stroke":
		for k: int in CREWS: if env.crew >= k: return CREWS[k]
	if n == "lur" and env.raid: return "lur.war"
	var q: String = SIZED[n][HULLS.find(env.hull)] if SIZED.has(n) and env.aboard else ""
	return q if q else ALSO.get(n, n)
## Within so many seconds a name is not heard again: a pack that starts up together, a shoal that leaps, an armful of logs. All others: 0.018.
const GAP := {"bar_door": 0.5, "shout_alarm": 0.25, "ship.luff": 2.2, "ship.creak": 3.4, "ship.crack": 1.6, "ship.spray": 1.7, "wolf": 0.45, "boar": 0.45, "bear": 0.7, "man": 0.2, "deer": 1.0, "crow": 0.7, "tell": 0.12, "lay": 0.07, "splash": 0.09, "thud": 0.06, "bush": 0.35}

static var it: Snd
static var pick := {"effects": "new", "music": "new", "one": {}}
static var vol := {"effects": 0.8, "world": 0.7, "music": 0.32}
static var heard: Array[String] = []     ## what was asked for lately, for the tests
static var log := []                     ## with `logging` all of it: [when, name, how it was asked for, how loud at his ear (times the file), how far off, how high]
static var spent := 0                    ## microseconds single sounds have cost since it began, and
static var late := []                    ## the files that had to be read in the very frame that wanted them: for the tests, should be none
static var region := "home"               ## which water he is in: "home", "south", "north"
static var logging := false              ## a test wants to know (game/tests/heard.gd): nothing sounds, but the place and the music are decided as in play

var mute := false                        ## set before it enters the scene: nothing sounds at all
var loud := 0.8:                         ## everything together
	set(v):
		loud = v
		AudioServer.set_bus_volume_db(0, _db(v / 0.8))
var index := {}                          ## set -> {sounds, music}
var words := {}                          ## names.json
var streams := {}                        ## a song's file -> stream, read when it is first wanted
var bags := {}                           ## name -> the takes not yet played this round
var pool: Array[AudioStreamPlayer] = []
var pool3: Array[AudioStreamPlayer3D] = []
var turn := 0
var turn3 := 0
var now := 0.0                           ## seconds since it began
var said := {}                           ## name -> when last, for the same sound twice in one moment
var ear := AudioListener3D.new()         ## he hears from his own head, a little toward the eye, turned as the eye is: so what is beside him is as loud however far back the eye is drawn


func _ready() -> void:
	it = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	for s: String in SETS:
		index[s] = _json(s + "/index.json")
		if index[s].is_empty(): index[s] = {"sounds": {}, "music": {}}
	words = _json("names.json")
	_buses()
	load_settings()
	for i in HANDS:
		var a := AudioStreamPlayer.new()
		add_child(a)
		pool.append(a)
	for i in VOICES:
		var a := AudioStreamPlayer3D.new()
		a.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		a.max_db = 0.0
		a.panning_strength = 0.8
		a.attenuation_filter_cutoff_hz = 6000.0
		a.attenuation_filter_db = -18.0
		add_child(a)
		pool3.append(a)
	add_child(ear)
	if not mute: _ahead()


func _json(f: String) -> Dictionary:
	if not FileAccess.file_exists(DIR + f): return {}
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + f))
	return j if j is Dictionary else {}


static func _db(v: float) -> float: return linear_to_db(maxf(0.00001, v))


func _buses() -> void:
	for n: String in ["Effects", "World", "Music", "Outside"]:      # outside: what is dulled by walls when he is within them
		if AudioServer.get_bus_index(n) >= 0: continue
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, n)
		AudioServer.set_bus_send(AudioServer.bus_count - 1, "World" if n == "Outside" else "Master")
		if n == "Outside":      # both always stand there, open: a filter that is switched on in the middle of a sound ticks, and so does a bus's own loudness when it moves
			var walls := AudioEffectLowPassFilter.new()
			walls.cutoff_hz = OPEN
			AudioServer.add_bus_effect(AudioServer.bus_count - 1, walls)
			AudioServer.add_bus_effect(AudioServer.bus_count - 1, AudioEffectAmplify.new())
	if AudioServer.get_bus_effect_count(0) == 0:
		var top := AudioEffectHardLimiter.new()      # many blows at once never crackle
		top.ceiling_db = -0.5
		AudioServer.add_bus_effect(0, top)
	for n: String in ["Effects", "World"]:
		var b := AudioServer.get_bus_index(n)
		if AudioServer.get_bus_effect_count(b): continue
		var hall := AudioEffectReverb.new()          # the rock answers in a cave
		hall.room_size = 0.62
		hall.damping = 0.55
		hall.wet = 0.0
		hall.dry = 1.0
		hall.hipass = 0.12
		hall.predelay_msec = 45.0
		hall.predelay_feedback = 0.15
		AudioServer.add_bus_effect(b, hall)
		AudioServer.set_bus_effect_enabled(b, 0, false)


# ------------------------------------------------------------------ what there is, and which of it plays

## The entry of a sound under the choice that holds for it: {"set", "g", "f", ...}; empty if nobody has it.
func _entry(kind: String, name_: String) -> Dictionary:
	var want: String = pick.one.get(("song:" if kind == "music" else "") + name_, pick["music" if kind == "music" else "effects"])
	return _look(kind, name_, want)

func _look(kind: String, name_: String, want: String) -> Dictionary:
	if kind == "sounds": name_ = _word(name_)
	var parts := want.split("@")
	var key := name_ + ("@" + parts[1] if parts.size() > 1 else "")
	for s: String in [parts[0]] + SETS:
		if index.has(s):
			for k: String in [key, name_]:
				if index[s][kind].has(k):
					var e: Dictionary = index[s][kind][k]
					e.set = s
					e.key = s + "/" + k
					return e
	return {}

func _file(e: Dictionary, i := 0) -> String: return e.set + "/" + (e.f[i] if e.f is Array else e.f)

func _stream(e: Dictionary, i := 0) -> AudioStream:
	var f := _file(e, i)
	if not kept.has(f): _collect()
	if not kept.has(f):
		kept[f] = _read(f, e.has("loop"))
		late.append(f)
	return kept[f]

## Every single sound and every bed is read before anybody hears it. What held a frame up was the disk, not the reading of what came from it: 0.6 ms a file, now and then 10 or 50, when Windows had it not at hand, and a raid
## begins some 200 of them. All of them together are 46 MB as they lie there, and one thread beside the game has them in a few seconds, from the moment the game starts; they stay when the scene is made anew.
static var kept := {}      ## file -> stream
var _reader: Thread
var _here := []            ## what the thread has read and nobody has fetched: [file, stream]
var _lock := Mutex.new()
var _enough := false       ## the scene goes: it stops after the file it is at

func _ahead() -> void:
	if _reader: return
	var L := {}
	for beds_ in [true, false]:      # wind and sea first: they sound from the first frame
		for s: String in SETS:
			for n: String in index[s].sounds:
				var e := _entry("sounds", n)
				if e.has("loop") == beds_: for i in e.f.size(): if not kept.has(_file(e, i)): L[_file(e, i)] = beds_
	if L.is_empty(): return
	_reader = Thread.new()
	_reader.start(_read_all.bind(L), Thread.PRIORITY_LOW)

func _read_all(L: Dictionary) -> void:
	for f: String in L:
		if _enough: return
		var s := _read(f, L[f])
		_lock.lock()
		_here.append([f, s])
		_lock.unlock()

func _collect() -> void:
	if _reader == null: return
	var done := not _reader.is_alive()      # asked first: what it laid down last is then fetched below
	_lock.lock()
	var L := _here
	_here = []
	_lock.unlock()
	for q: Array in L: if not kept.has(q[0]): kept[q[0]] = q[1]
	if done:
		_reader.wait_to_finish()
		_reader = null

static func _read(f: String, round_and_round: bool) -> AudioStream:
	var b := FileAccess.get_file_as_bytes(DIR + f)
	var s: AudioStream
	if b.is_empty(): push_warning("no sound file " + f)
	elif f.ends_with(".mp3"):
		s = AudioStreamMP3.new()
		s.data = b
	else: s = AudioStreamOggVorbis.load_from_buffer(b)
	if s and round_and_round: s.loop = true
	return s

var reading := {}          ## a song's file -> the task that reads it: a long one would hold the picture up for half a second

## A song, once it has been read; null until then.
func _song(e: Dictionary) -> AudioStream:
	var f := _file(e)
	if streams.has(f): return streams[f]
	if not reading.has(f):
		var got := []
		reading[f] = [WorkerThreadPool.add_task(func(): got.append(_read(f, not e.has("rest")))), got]
	elif WorkerThreadPool.is_task_completed(reading[f][0]):
		WorkerThreadPool.wait_for_task_completion(reading[f][0])
		streams[f] = reading[f][1][0]
		reading.erase(f)
	return streams.get(f)

func _exit_tree() -> void:
	_enough = true
	if _reader: _reader.wait_to_finish()
	_reader = null
	for q: Array in _here: kept[q[0]] = q[1]
	for f: String in reading: WorkerThreadPool.wait_for_task_completion(reading[f][0])
	reading.clear()

## One of its takes, never the same twice running: a bag that is emptied before it is filled again.
func _take(e: Dictionary) -> AudioStream:
	return _stream(e, _which(e))

func _which(e: Dictionary) -> int:
	var n: int = e.f.size()
	if n == 1: return 0
	var bag: Array = bags.get(e.key, [])
	if bag.is_empty():
		bag = range(n)
		bag.shuffle()
		if bag[-1] == e.get("last", -1): bag.push_front(bag.pop_back())
		bags[e.key] = bag
	e.last = bag.pop_back()
	return e.last


# ------------------------------------------------------------------ single sounds

static func say(n: String, v := 1.0, rate := 1.0) -> void:
	var u := Time.get_ticks_usec()
	_hear(n)
	if it: it._say(n, v, rate)
	spent += Time.get_ticks_usec() - u

## Heard from a place in the world: softer and duller the farther off.
static func at(n: String, where: Vector3, v := 1.0, rate := 1.0) -> void:
	var u := Time.get_ticks_usec()
	_hear(n)
	if it: it._at(n, where, v, rate)
	spent += Time.get_ticks_usec() - u

## The rock answers what was last heard from a place under that name: the same recording at the same pitch, `times` times, `gap` seconds apart, softer and duller each time
## (v, a half of v, a third). Call it right after `at`; if that one did not sound, neither does this.
static func echo(n: String, where: Vector3, v: float, gap: float, times: int) -> void:
	if it: it._echo(n, where, v, gap, times)

## Lets a sound that still goes on die away: the rush of a falling tree, when it has struck the ground.
static func cut(n: String, secs := 0.2) -> void:
	if it == null: return
	for a: Node in it.pool + it.pool3:
		if a.playing and str(a.get_meta("key", "")).get_slice("/", 1).get_slice("@", 0) == n:
			var t := it.create_tween()
			t.tween_property(a, "volume_db", -60.0, secs)
			t.tween_callback(a.stop)

## A footfall.
static func step(ground: String, v := 1.0) -> void: say("step_" + ground, v)

static func _hear(n: String) -> void:
	heard.append(n)
	if heard.size() > 200: heard = heard.slice(100)

## Whether it may sound now; two of one name in the same moment are one.
func _may(n: String, players: Array, key: String) -> bool:
	if _just(n): return false
	var same := 0
	for a: Node in players:
		if a.playing and a.get_meta("key", "") == key: same += 1
	if same >= SAME: return false
	said[n] = now
	return true

func _just(n: String) -> bool: return now - float(said.get(n, -9.0)) < GAP.get(n, 0.018)

func _note(n: String, how: String, v: float, far := 0.0, rate := 1.0) -> void:
	if logging: log.append([now, n, how, v, far, rate])

func _say(n: String, v: float, rate: float) -> void:
	if n.begins_with("rune."): n = _then(n)
	if logging:
		if _just(n): return
		if mute or loud <= 0.0: said[n] = now      # else _may writes it down, and would find it said already
		_note(n, "say", v * float(_entry("sounds", n).get("g", 0.0)), 0.0, rate)
	if mute or loud <= 0.0 or v <= 0.0: return
	var e := _entry("sounds", n)
	if e.is_empty() or not _may(n, pool, e.key): return
	_play(e, v, rate)

func _play(e: Dictionary, v: float, rate: float, bus := "") -> void:
	var a := pool[turn]
	for i in pool.size():      # a free one, else the one that has sounded longest
		if not pool[(turn + i) % pool.size()].playing:
			a = pool[(turn + i) % pool.size()]
			break
	turn = (pool.find(a) + 1) % pool.size()
	_dress(a, e, v, rate)
	if bus: a.bus = bus
	a.play()

## How many metres a name keeps its full loudness: what its own entry says, else FAR.
func _reach(n: String) -> float:
	var far := float(_entry("sounds", n).get("far", FAR.get(n, 7.0)))
	return far * (1.0 - 0.35 * env.snow) if far < 40.0 else far      # snow swallows sound: what is off a little is soon gone

var lately := {}           ## name -> [recording, pitch] of the last one heard from a place, for its echo
var echoes := []           ## those still to come: [when, name, where, how loud, recording, pitch, dulled over so many Hz]

func _at(n: String, where: Vector3, v: float, rate: float) -> void:
	if n.begins_with("rune."): n = _then(n)
	lately.erase(n)
	var far := _reach(n)
	var d := ear.position.distance_to(where)
	if d > far * 14.0 or v <= 0.0: return
	var e := _entry("sounds", n)
	if logging:
		if _just(n): return
		if mute or loud <= 0.0: said[n] = now      # else _may writes it down, and would find it said already
		_note(n, "at", v * float(e.get("g", 0.0)) * minf(1.0, far / maxf(0.1, d)), d, rate)
	if mute: lately[n] = [null, rate]      # nothing sounds, but the log tells of the echo too
	if mute or loud <= 0.0 or e.is_empty() or not _may(n, pool3, e.key): return
	var a := _play_at(e, where, far, v, rate)
	lately[n] = [a.stream, a.pitch_scale]

func _echo(n: String, where: Vector3, v: float, gap: float, times: int) -> void:
	if not lately.has(n): return
	for k in times: echoes.append([now + gap * (k + 1), n, where, v / (k + 1), lately[n][0], lately[n][1], 2600.0 * pow(0.6, k)])

func _answer() -> void:
	if echoes.is_empty() or not echoes.any(func(q): return now >= q[0]): return
	var due := echoes.filter(func(q): return now >= q[0])
	echoes = echoes.filter(func(q): return now < q[0])
	for q: Array in due:
		var e := _entry("sounds", q[1])
		var far := _reach(q[1])
		var d := ear.position.distance_to(q[2])
		_note(q[1], "echo", q[3] * float(e.get("g", 0.0)) * minf(1.0, far / maxf(0.1, d)), d, q[5])
		var free := pool3.filter(func(p): return not p.playing)
		if mute or loud <= 0.0 or q[4] == null or free.is_empty(): continue      # an echo takes no other sound's voice
		var a: AudioStreamPlayer3D = free[0]
		a.stream = q[4]
		a.bus = e.get("bus", "Effects")
		a.pitch_scale = q[5]
		a.volume_db = _db(minf(1.4, q[3] * float(e.g)))
		a.unit_size = far
		a.position = q[2]
		a.attenuation_filter_cutoff_hz = q[6]
		a.set_meta("key", e.key + "/echo")      # so it does not count among the four of one name
		a.play()

func _play_at(e: Dictionary, where: Vector3, far: float, v: float, rate: float, bus := "") -> AudioStreamPlayer3D:
	var a := pool3[turn3]
	for i in pool3.size():
		if not pool3[(turn3 + i) % pool3.size()].playing:
			a = pool3[(turn3 + i) % pool3.size()]
			break
	turn3 = (pool3.find(a) + 1) % pool3.size()
	_dress(a, e, v, rate)
	if bus: a.bus = bus
	a.unit_size = far
	a.position = where
	a.attenuation_filter_cutoff_hz = 6000.0
	a.play()
	return a

## Where his ears are, once a frame.
func _listen() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null: return
	var at := cam.global_position
	if Main.it and Main.it.hero and not Main.it.free_eye: at = (Main.it.hero.p + Vector3(0, 1.6, 0)).lerp(at, 0.25)
	ear.transform = Transform3D(cam.global_basis, at)
	if not ear.is_current(): ear.make_current()

func _dress(a: Node, e: Dictionary, v: float, rate: float) -> void:
	var wide := float(e.get("spread", 0.05))
	a.stream = _take(e)
	a.bus = e.get("bus", "Effects")
	a.pitch_scale = maxf(0.05, rate * float(e.get("pitch", 1.0)) * randf_range(1.0 - wide, 1.0 + wide))
	a.volume_db = _db(minf(1.4, v * float(e.g))) + randf_range(-1.0, 0.6)
	a.set_meta("key", e.key)


# ------------------------------------------------------------------ sounds that go on

var beds := {}

## A sound that goes on: how loud it is to be from now, and above which pitch it is dulled (a roof, a cave's mouth). It eases there by itself.
static func bed(n: String, v: float, lp := 12000.0) -> void:
	if it: it._bed(n, v, lp)

## Falling water, louder the nearer.
static func water(v: float) -> void: bed("fallwater", v * 0.34)

const OPEN_AIR := ["wind", "whistle", "leaves", "wash", "brook", "fallwater"]      ## dulled by the walls round him
const PLACED := ["fire", "brook", "city_harbour", "harbour_night", "city_market", "city_street", "city_night", "inn", "church", "castle", "skuggaby", "warmhouse", "fjord_ice", "troll_deep", "bees", "frogs", "blaze", "town_awake", "skuggaby_market"]      ## heard from where they are

const OFF := 4.0          ## a bed's player stands so many metres from his ear, always: only on which side is heard, never how far (a thing at his very ear is as loud as Godot allows, whatever was asked: 13 to 50 dB too much until 2026-12-29)
const SIDE := 0.7         ## how much of it one ear has more than the other when it lies all to one side

## where: the place it comes from; how near or far that is, is said by v alone, and the place only tells which side it is heard on. null: all round him; asked for at 0 it dies away where it was.
func _bed(n: String, v: float, lp := 12000.0, tc := 0.5, where: Variant = null) -> void:
	if logging: on_now[n] = v * float(_entry("sounds", n).get("g", 0.0)) if v >= 0.002 else 0.0
	if mute: return
	if not beds.has(n):
		if v < 0.002: return
		var e := _entry("sounds", n)
		if e.is_empty(): return
		var a: Node = AudioStreamPlayer3D.new() if n in PLACED else AudioStreamPlayer.new()
		if a is AudioStreamPlayer3D:
			a.attenuation_filter_cutoff_hz = 20500.0
			a.unit_size = OFF
		a.stream = _stream(e)
		a.bus = "Outside" if n in OPEN_AIR else "World"
		a.volume_db = -80.0
		add_child(a)
		beds[n] = {"a": a, "e": e, "v": 0.0, "want": v, "lp": lp, "lp_now": lp, "tc": tc, "side": Vector3.ZERO, "at": null}
	beds[n].want = v
	beds[n].lp = lp
	beds[n].tc = tc
	if v > 0.0 or where != null: beds[n].at = where

var on_now := {}      ## with `logging`: how loud each of them is asked to be

func _beds(dt: float) -> void:
	for n: String in beds:
		var b: Dictionary = beds[n]
		var a: Node = b.a
		if a is AudioStreamPlayer3D:
			var to := (b.at as Vector3 - ear.position).limit_length(1.0) if b.at != null else Vector3.ZERO
			b.side = b.side.lerp(to, 1.0 - exp(-dt / 0.25)) if a.playing else to      # from one fire to the next it glides over, and nothing leaps to the other ear
			a.panning_strength = SIDE * b.side.length()
			a.position = ear.position + (b.side.normalized() if b.side.length() > 0.001 else -ear.basis.z) * OFF
		b.v += (b.want - b.v) * (1.0 - exp(-dt / b.tc))
		if b.v < 0.0008 and b.want < 0.0008:
			if a.playing: a.stop()
			continue
		if not a.playing: a.play(randf() * a.stream.get_length() * 0.98)
		a.volume_db = _db(b.v * float(b.e.g))
		if a is AudioStreamPlayer3D: a.max_db = a.volume_db      # when he is moved in one leap it may be nearer for a moment
		if b.lp < 11000.0 and not b.has("bus"): _own_bus(n, b)
		if b.has("bus"):
			b.lp_now += (b.lp - b.lp_now) * (1.0 - exp(-dt / 0.15))
			b.dull.cutoff_hz = clampf(b.lp_now, 60.0, 18000.0)

## A bed that is dulled has a bus of its own, with the filter on it.
func _own_bus(n: String, b: Dictionary) -> void:
	var name_ := "bed " + n
	var i := AudioServer.get_bus_index(name_)
	if i < 0:
		AudioServer.add_bus()
		i = AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, name_)
		AudioServer.set_bus_send(i, "World")
		AudioServer.add_bus_effect(i, AudioEffectLowPassFilter.new())
	b.bus = name_
	b.dull = AudioServer.get_bus_effect(i, 0)
	b.a.bus = name_


# ------------------------------------------------------------------ the sound of the place he stands in (the browser version's ambient.js)

## What is round him, as often as the game likes: trees, shore 0..1; night, dusk 0..1; fire 0..1 how near; torch; wind 0..1; brook, lake 0..1;
## snow 0..1 how much of it lies; ice 0..1 how near a frozen water that sings; aboard, sail 0..1; fells 0..3 how high up; cave "" or "troll", "mine", "sea"; leafy 0..1 how many of the trees have leaves; rain 0..1 (or snow);
## season; inside 0..1 how far walls and a roof shut the world out. And where: fire_at, brook_at, lake_at, sea_at (a place or null), trees_at (tops of trees).
static func around(e: Dictionary) -> void:
	if not it: return
	it.told = it.now
	for k: String in e: it.env[k] = e[k]

const HULLS := ["small", "mid", "great"]
var env := {"hull": "small", "crew": 0, "swims": false, "raid": false, "trees": 0.0, "shore": 0.0, "night": 0.0, "dusk": 0.0, "fire": 0.0, "torch": false, "wind": 0.35, "brook": 0.0, "aboard": false, "sail": 0.0, "fells": 0.0, "cave": "",
	"leafy": 1.0, "lake": 0.0, "rain": 0.0, "season": "summer", "snow": 0.0, "ice": 0.0, "inside": 0.0, "fire_at": null, "brook_at": null, "lake_at": null, "sea_at": null, "trees_at": []}
var told := -9.0
var next := {"gust": 2.0, "wave": 1.5, "bird": 2.0, "cuckoo": 40.0, "owl": 14.0, "cricket": 1.0, "crackle": 0.3, "drop": 2.0, "creak": 12.0, "boom": 3.0, "lap": 1.0, "slap": 1.0, "icesing": 25.0}
var gust := 0.0
var gust_to := 0.0

const OPEN := 16000.0     ## above this nothing is dulled: no walls (at 20000 the filter itself ticks as it begins to close)
var within := 0.0        ## how shut in he is now: eased

## One sound of the place, on the side it comes from. How far off it seems is said by v; out: walls dull it.
func _single(n: String, v: float, where: Variant = null, out := true) -> void:
	var e := _entry("sounds", n)
	_note(n, "place", v * float(e.get("g", 0.0)), ear.position.distance_to(where) if where != null else 0.0)
	if mute or e.is_empty(): return
	if where == null: _play(e, v, 1.0, "Outside" if out else "")
	else: _play_at(e, where, maxf(0.5, ear.position.distance_to(where)), v, 1.0, "Outside" if out else "")

## A place round him: so many metres off, so high.
func _round(least: float, most: float, high: float) -> Vector3:
	var a := randf() * TAU
	return ear.position + Vector3(sin(a), 0, cos(a)) * randf_range(least, most) + Vector3.UP * high

## Out on the ice, toward the sea if he stands ashore.
func _far_ice() -> Vector3:
	if env.sea_at == null: return _round(120.0, 200.0, 0.0)
	var to: Vector3 = env.sea_at - ear.position
	return ear.position + Vector3(to.x, 0, to.z).normalized().rotated(Vector3.UP, randf_range(-0.7, 0.7)) * 160.0

func _treetop() -> Vector3:
	return env.trees_at.pick_random() if env.trees_at.size() else _round(12.0, 30.0, 8.0)

func _walls(dt: float) -> void:
	var to: float = clampf(env.inside, 0.0, 1.0)
	if within == to: return
	within = move_toward(within, to, dt * 2.0)
	var b := AudioServer.get_bus_index("Outside")
	AudioServer.get_bus_effect(b, 0).cutoff_hz = OPEN * pow(800.0 / OPEN, within)      # 800 with all shut
	AudioServer.get_bus_effect(b, 1).volume_db = -5.0 * within

const ROCK := 0.16        ## how much of a sound the rock gives back in a cave

## The rock answers on that bus, or no longer: it comes and goes within a third of a second.
func _rock(bus: String, on: bool, dt: float) -> void:
	var b := AudioServer.get_bus_index(bus)
	var hall: AudioEffectReverb = AudioServer.get_bus_effect(b, 0)
	var to := ROCK if on else 0.0
	if hall.wet == to and AudioServer.is_bus_effect_enabled(b, 0) == on: return
	hall.wet = move_toward(hall.wet, to, ROCK * dt * 3.0)
	AudioServer.set_bus_effect_enabled(b, 0, on or hall.wet > 0.0)

func _ambience(dt: float) -> void:
	for k: String in next: next[k] -= dt
	_walls(dt)
	var calm: float = 1.0 - minf(1.0, env.rain * 1.2)      # birds and crickets hold their peace in the rain, and are still in a storm
	var cave: String = env.cave if env.cave else ""
	var out := 0.0 if cave else 1.0
	var day: float = 1.0 - env.night
	var aboard := bool(env.aboard)
	for b: String in ["Effects", "World"]: _rock(b, cave != "", dt)
	# the wind: gusts come and go; leaves with it where trees are
	if next.gust <= 0.0:
		gust_to = 0.5 + randf() * 0.5 if randf() < 0.6 else randf() * 0.25
		next.gust = 2.5 + randf() * 6.0
	gust += (gust_to - gust) * minf(1.0, dt * 0.55)
	var hush := clampf(1.6 - 2.0 * env.wind, 0.0, 1.0)      # a hard wind is as loud in the snow
	_bed("wind", (0.014 + 0.05 * env.wind + 0.07 * maxf(0.0, env.wind - 0.6)) * (1.0 + 1.3 * gust) * (1.0 + 0.45 * env.fells) * (1.35 if aboard else 1.0) * (1.0 - 0.3 * env.trees) * (1.0 - 0.25 * env.night) * (1.0 - 0.35 * env.snow * hush) * out)
	_bed("whistle", (0.006 + 0.014 * gust if env.fells >= 2.0 else 0.0) * out, 12000.0, 0.7)
	_bed("leaves", 0.03 * env.trees * (0.25 + 0.75 * env.leafy) * (0.2 + gust) * (0.7 + env.wind) * (1.0 - 0.5 * env.snow * hush) * out)      # needles only sough, and less with snow on them
	# the sea: a wave, and its wash low between them
	var shore: float = 0.5 if aboard else env.shore
	_bed("wash", 0.012 * shore * out, 12000.0, 0.8)
	if next.wave <= 0.0:
		next.wave = 1.2 + randf() * 0.8 if randf() < 0.18 else 4.6 + randf() * 5.4
		if shore > 0.1 and out > 0.0: _single("wave", shore * shore * (0.75 + randf() * 0.5) * (0.6 if aboard else 1.0), null if aboard else env.sea_at)
	if next.lap <= 0.0:
		next.lap = 0.7 + randf() * 1.3
		if cave == "sea": _single("lap", 1.0)
		elif env.lake > 0.05 and out: _single("lap", 2.0 * env.lake, env.lake_at)
	for n: String in HULLS: _bed("hull_" + n, 0.16 + 0.84 * env.sail if aboard and n == env.hull else 0.0)
	if next.slap <= 0.0:
		next.slap = (1.5 - 0.9 * env.sail + randf() * 0.7) * [1.0, 1.3, 2.4][HULLS.find(env.hull)]      # they are the small boat's; a great hull has its own weight (hull_plunge)
		if aboard: _single("slap", 0.5 + 0.7 * env.sail, null, false)
	# birds by day, an owl at night, crickets from dusk
	if next.bird <= 0.0:
		var many: float = out * day * day * (0.12 + env.trees) * (1.0 - 0.35 * minf(1.0, env.fells)) * calm * (0.4 if env.season == "winter" else 1.0)
		if env.shore > 0.6: many = maxf(many, 0.2 * day * out)
		next.bird = 1.0 + randf() * 2.0
		if many > 0.02 and randf() < many * 1.3:
			next.bird = 1.6 + (0.5 + randf() * 3.4) / maxf(0.15, many)
			var who := _which_bird()
			_single(who, 1.0 if randf() < 0.35 else 0.45 + randf() * 0.3, _round(14.0, 40.0, 14.0) if who in ["gull", "raven", "crow"] else _treetop())
	if next.cuckoo <= 0.0:
		next.cuckoo = 50.0 + randf() * 90.0
		if out and day > 0.8 and env.trees > 0.25 and env.fells < 1.0 and calm > 0.7 and env.season in ["spring", "summer"]: _single("cuckoo", 1.0, _round(40.0, 70.0, 8.0))
	if next.owl <= 0.0:
		next.owl = 16.0 + randf() * 34.0
		if out and env.night > 0.7 and env.trees > 0.2 and calm > 0.7: _single("owl", 1.0, _treetop())
	if next.cricket <= 0.0:
		var many: float = maxf(env.dusk, env.night * 0.8) * (0.3 if env.fells else 1.0) * (1.0 - 0.6 * env.shore) * out * calm * (0.0 if env.season == "winter" else 0.4 if env.season == "autumn" else 1.0)
		next.cricket = 1.5
		if many > 0.15 and not aboard:
			next.cricket = (0.9 + randf() * 1.5) / minf(1.0, many + 0.2)
			_single("cricket", 1.0, _round(5.0, 14.0, -1.4))
	# a frozen lake, or the frozen sea: now and then it sings, far out, oftener in the cold of the night
	if next.icesing <= 0.0:
		next.icesing = randf_range(50.0, 150.0) * (1.0 - 0.4 * env.night)
		if out and env.ice > 0.2: _single("icesing", env.ice * randf_range(0.5, 1.0), _far_ice())
	# fire: its low roar, the crackle, a pop
	var fire: float = maxf(env.fire, 0.3 if env.torch else 0.0)
	var hearth: Variant = env.fire_at if env.fire > 0.0 else null
	_bed("fire", 0.035 * fire, 12000.0, 0.4, hearth)
	if next.crackle <= 0.0:
		next.crackle = 0.04 + randf() * randf() * 0.5
		if fire > 0.03: _single("pop" if randf() < 0.07 else "crackle", fire, hearth, false)
	_bed("brook", 0.055 * env.brook * out, 12000.0, 0.5, env.brook_at)
	# in a cave: its low tone, drops, the mine's timber, the sea's slow boom
	_bed("cave", (0.03 if cave == "sea" else 0.045) if cave else 0.0, 12000.0, 0.8)
	if cave == "": return
	if next.drop <= 0.0:
		next.drop = (1.6 if cave == "sea" else 5.0 if cave == "mine" else 2.6) * (0.4 + randf() * 1.6)
		_single("drop", 0.6 + randf() * 0.9, _round(3.0, 14.0, 0.0), false)
	if next.creak <= 0.0:
		next.creak = 12.0 + randf() * 26.0
		if cave == "mine": _single("creak", 0.4, _round(4.0, 12.0, 1.0), false)
	if next.boom <= 0.0:
		next.boom = 5.5 + randf() * 5.0
		if cave == "sea": _single("boom", 1.0, null, false)

func _which_bird() -> String:
	var k := randf()
	if env.season == "winter" and env.shore <= 0.55: return "raven" if k < 0.2 else "crow" if k < 0.45 else "tit" if k < 0.8 else "sparrow"      # who stays
	if env.shore > 0.55 and k < 0.5 * env.shore: return "gull"
	if env.fells >= 2.0 and k < 0.6: return "raven"
	if env.trees < 0.25 and k < 0.3: return "crow"
	if env.trees > 0.5 and k > 0.93: return "pecker"
	return "tit" if k < 0.24 else "warbler" if k < 0.48 else "blackbird" if k < 0.7 else "finch" if k < 0.86 else "sparrow"


# ------------------------------------------------------------------ music

var held := {}             ## the places that hold now, besides the hour's
var hour := "day"
var taste := []            ## the menu lets him hear a song: [place, variant]
var players := []          ## {a, key, v, want, secs}
var left := {}             ## song -> [where it was left, when]
var again := {}            ## place -> which of its songs is next

## The music of a place from now on; with `false` when he leaves it. "" or "day" leaves them all: the hour decides again.
static func place(n: String, on := true) -> void:
	if not it: return
	if n == "fight" and not FIGHT_MUSIC:
		if it.hunted and not on: it.rest_to = maxf(it.rest_to, it.now + it._rest(10.0, 25.0))      # no piece the moment it is over, as if it were a sign
		it.hunted = on
		return
	if n == "" or n in ["day", "dusk", "night"]: it.held.clear()
	elif on: it.held[n] = true
	else: it.held.erase(n)

## What is to play now: the place's name, in the water he is in.
func where() -> String:
	if taste.size(): return taste[0]
	var p := hour
	for i in range(PLACES.size() - 1, 2, -1):
		if held.has(PLACES[i]):
			p = PLACES[i]
			break
	if p in ["day", "dusk", "night", "village"] and held.has("city"): return "city" if hour != "night" else p
	return REGIONS.get(region, {}).get(p, p)

## What a place has under the choice that holds. "new": its quiet pieces, which come and go (Robin, 2026-12-28: "a bit like in breath of the wild, where it comes and
## goes now and then ... more ambient"); where it has none, its songs. "whole": the new songs from end to end, taking turns. "old": the 2D game's. Chosen by itself: that one.
func songs(p: String) -> Array:
	var one: String = taste[1] if taste.size() and taste[1] != "" else pick.one.get("song:" + p, "")
	if one != "":
		var o := _look("music", p, one)
		return [o] if o.size() else []
	var from: String = "new" if pick.music == "whole" else pick.music
	var M: Dictionary = index.get(from, {}).get("music", {})
	var L := []
	for k: String in M:
		if (k == p or k.begins_with(p + "@")) and not M[k].has("apart") and not (pick.music == "whole" and M[k].has("rest")):
			L.append(_look("music", p, from + ("@" + k.split("@")[1] if k.contains("@") else "")))
	var quiet := L.filter(func(q): return q.has("rest"))
	if quiet.size(): return quiet
	if L.is_empty():
		var e := _look("music", p, from)
		if e.has("rest"): e = _look("music", p, "new@whole")
		if e.size(): L.append(e)
	return L

# The quiet pieces: one is played once and lets itself out, then for a good while there is only the wind, the sea and the birds.
var rest_to := 0.0         ## until then no piece begins
var hunted := false        ## something is after him, and there is no music for it: no piece begins
var over_at := -99.0       ## when the last one ended
var coming := {}           ## the one that is being read
var been := {}             ## place -> when he was last there

## How often a piece comes (Robin, 2026-12-29: "I like how it is now, but it would be nice to have the option to have music more often, or always also"): 0 as it was, 1 the rests a third as long,
## 2 one after the other with a breath between them (the numbers mine). Under 1 and 2 every third piece is a neighbour's, for three or four of its own would come round too soon. In a fight and after one it is as ever.
const BREATH := [4.0, 10.0]
const KIN := {"day": ["mountain", "village", "dusk"], "dusk": ["day", "night"], "night": ["dusk"], "mountain": ["day", "sea"], "sea": ["mountain", "day"], "village": ["day", "dusk"], "cave": ["night"],
	"south": ["south_village", "south_dusk", "south_sea"], "south_dusk": ["south", "south_village"], "south_sea": ["south", "south_dusk"], "south_village": ["south", "city"], "city": ["south_village", "south"],
	"north": ["skuggaby", "north_sea"], "north_night": ["north"], "north_sea": ["north"], "skuggaby": ["north", "north_night"], "trolls": ["cave"]}
var often := 0:
	set(v):
		v = clampi(v, 0, 2)
		if v == often: return
		var more := v > often
		often = v
		if hunted or players.any(func(q): return q.has("once") and q.a.playing): return      # what sounds is played to its end; the rest after it is the new one
		if more: rest_to = minf(rest_to, now + randf_range(2.0, 5.0))      # he has asked for music: here it is
		else: rest_to = maxf(rest_to, over_at + _rest(80.0, 200.0))
var counted := 0           ## pieces begun

func _rest(least: float, most: float) -> float:
	if often == 2: return randf_range(BREATH[0], BREATH[1])
	return randf_range(least, most) * (0.33 if often == 1 else 1.0)

## Whose piece comes next: its own, or now and then a neighbour's.
func _kin(e: Dictionary, p: String) -> Dictionary:
	counted += 1
	if often == 0 or counted % 3 or taste.size() or not KIN.has(p) or e.key.contains("@"): return e
	var L := songs(KIN[p][(counted / 3) % KIN[p].size()])
	return L[0] if L.size() and L[0].has("rest") else e

## He comes from one place to another: one he has not been in for a while may bring a piece soon, a fight leaves it quiet for a time.
func _arrive(from: String, to: String) -> void:
	var fresh: bool = now - float(been.get(to, -999.0)) > 240.0
	been[from] = now
	if taste.size(): return
	if from == "title": rest_to = now + _rest(8.0, 16.0)
	elif from in ["fight", "rite", "deep", "raid"]: rest_to = now + _rest(30.0, 70.0)
	elif (from in CAVES) != (to in CAVES) and players.any(func(q): return q.has("once")): rest_to = maxf(rest_to, now + randf_range(10.0, 25.0))      # the piece he had is left at the mouth of it
	elif fresh and not to in ["fight", "rite", "deep", "raid", "title"] and now - over_at > 40.0: rest_to = minf(rest_to, now + randf_range(5.0, 14.0))

## The piece that is to sound now, or nothing. One that has begun is played to its end wherever he goes, but not in or out of a cave.
func _piece(e: Dictionary, p: String) -> Dictionary:
	for q: Dictionary in players:
		if q.has("once") and q.want > 0.0 and q.a.playing and q.why == str(taste) and q.once.cave == (p in CAVES): return q.once
	if coming.get("of", "") != e.key:
		if taste.is_empty() and (now < rest_to or hunted): return {}
		var q := _kin(e, p)
		var i := _which(q)
		coming = {"f": q.f[i], "g": q.g, "set": q.set, "key": "%s#%d" % [q.key, i], "of": e.key, "rest": e.rest, "cave": p in CAVES}
	elif taste.is_empty() and (now < rest_to or hunted): return {}
	return coming

var _was := ""

func _music(dt: float) -> void:
	var p := where()
	if logging and p != _was: _note(p, "music", 1.0)
	if p != _was: _arrive(_was, p)
	_was = p
	_raid_tick()
	if mute: return
	for q: Dictionary in players.duplicate():
		if q.has("once") and (not q.a.playing or (q.v <= 0.0 and q.want <= 0.0)):      # it has let itself out, or something else came: now it is quiet
			over_at = now
			if not q.a.playing: rest_to = now + _rest(q.once.rest[0], q.once.rest[1])
			q.a.queue_free()
			players.erase(q)
	var L := songs(p) if not (p == "rite" and layered("rite")) else []      # the rite's layers are its music; without them it has a song
	if L.is_empty() and p == "south_dusk": L = songs("south")
	if L.is_empty() and p in ELSEWHERE: L = songs(HOME.get(p, "day"))
	if L.is_empty() and p == "dusk": L = songs("day")
	var e: Dictionary = {}
	if L.size() and L[0].has("rest"): e = _piece(L[0], p)
	elif L.size():
		var i: int = again.get(p, 0) % L.size()
		e = L[i]
		if L.size() > 1:
			var cur := players.filter(func(q): return q.key == e.key)
			if cur.size() and now > cur[0].until:      # heard twice through: the next one of this place
				again[p] = i + 1
				e = L[(i + 1) % L.size()]
	var key: String = e.get("key", "")
	if key != "" and not players.any(func(q): return q.key == key): _begin(e, p)
	var there := key == "" or players.any(func(q): return q.key == key)      # the one before plays on until the next has been read
	for q: Dictionary in players:
		q.want = 1.0 if q.key == key or not there else 0.0
		var secs: float = q.secs if q.want > 0.0 else (2.5 if p == "fight" else 5.0)
		q.v = move_toward(q.v, q.want, dt / secs)
		q.a.volume_db = _db(sin(q.v * PI / 2.0) * float(q.g))
	for q: Dictionary in players.duplicate():
		if q.v <= 0.0 and q.want <= 0.0 and there and not q.has("once"):
			left[q.key] = [q.a.get_playback_position(), now]
			q.a.stop()
			q.a.queue_free()
			players.erase(q)

func _begin(e: Dictionary, p: String) -> void:
	var song := _song(e)
	if song == null: return
	var a := AudioStreamPlayer.new()
	a.stream = song
	a.bus = "Music"
	a.volume_db = -80.0
	add_child(a)
	var from := 0.0
	if left.has(e.key) and now - left[e.key][1] < 90.0: from = left[e.key][0]      # gone only a moment: the song goes on where it was
	a.play(from)
	var first := players.is_empty()
	players.append({"a": a, "key": e.key, "v": 0.0, "want": 1.0, "g": e.get("g", 1.0), "secs": 1.0 if p == "fight" else 2.0 if first else 5.0, "until": now + a.stream.get_length() * 2.0 - from})
	if e.has("rest"):      # a quiet piece begins as softly as it was played
		players[-1].merge({"once": e, "why": str(taste), "v": 0.9, "secs": 0.5}, true)
		coming = {}


# ------------------------------------------------------------------ every frame

## How near the shore he is, how the waves stand there, and the night: what the game tells from the start. More comes through `around`.
func tick(coast: float, _wave: float, night: float) -> void:
	if now - told > 2.0:
		env.trees = 0.8 if coast > 12.0 else 0.3
		env.shore = maxf(0.0, 1.0 - absf(coast) / 34.0)
		env.night = night
		env.dusk = 1.0 - absf(night - 0.4) / 0.4 if night < 0.8 else 0.0
	if hour == "night": hour = "night" if night > 0.5 else "dusk"
	elif hour == "dusk": hour = "night" if night > 0.6 else "day" if night < 0.1 else "dusk"
	else: hour = "dusk" if night > 0.16 else "day"
	if night > 0.9: hour = "night"

const HOME := {"south_sea": "sea", "north_sea": "sea", "south_village": "village", "city": "village", "skuggaby": "village", "north_night": "night", "trolls": "cave", "south_dusk": "dusk"}      ## what plays there as long as it has nothing of its own


# ------------------------------------------------------------------ music in layers, which the game brings in and holds

## The rite's layers: from which point of its rise each begins to be heard, and by which it is there in full.
const RISE := {"drone": [0.0, 0.25], "men": [0.12, 0.45], "drum": [0.18, 0.4], "lur": [0.3, 0.5], "women": [0.4, 0.7], "drums": [0.5, 0.75], "strings": [0.62, 0.95], "storm": [0.78, 1.0]}

var stacks := {}           ## group -> {a: its player, s: the stream of all its layers, parts: name -> {i, g, v, want, secs}, read}

## One layer of a group ("rite.drums"): how loud it is to be from now, and in how many seconds it gets there. All of a group begin together and go round in step; when all are still it stops.
static func layer(n: String, v: float, secs := 4.0) -> void:
	if it: it._layer(n.get_slice(".", 0), n.get_slice(".", 1), v, secs)

## The rite's music as one thing: k from 0 (a low tone, far off) to 1 (all of it, before the strike). Under 0 everything is let go at once: the stillness.
## Nobody calls it for two minutes: it goes by itself, so that a rite broken off leaves nothing behind.
static func rite(k: float, secs := 3.0) -> void:
	if it == null: return
	it.rite_until = it.now + 120.0 if k >= 0.0 else INF
	bed("rite_wind", clampf(k, 0.0, 1.0) * 0.9 + 0.1 if k >= 0.0 else 0.0)
	for n: String in RISE:
		var v := smoothstep(RISE[n][0] - 0.001, RISE[n][1], k) if k >= 0.0 else 0.0
		if n == "drone" and k >= 0.0: v = maxf(v, 0.4)
		layer("rite." + n, v, secs if k >= 0.0 else 0.3)

## Whether a group's layers are being played.
func layered(group: String) -> bool: return stacks.has(group)

func _layer(group: String, part: String, v: float, secs: float) -> void:
	if logging: on_now[group + "." + part] = v
	if not stacks.has(group):
		var e: Dictionary = index.new.get("layers", {}).get(group, {})
		if e.is_empty() or v <= 0.0 or pick.music == "old" or pick.one.get("song:" + group, "") == "old": return
		var s := {"a": null, "s": null, "parts": {}, "read": []}
		var i := 0
		for n: String in e:
			s.parts[n] = {"i": i, "g": e[n].g, "v": 0.0, "want": 0.0, "secs": 1.0}
			i += 1
		stacks[group] = s
		if not mute:
			for n: String in e: s.read.append(_song({"set": "new", "f": e[n].f}))
	var q: Dictionary = stacks[group].parts.get(part, {})
	if q.is_empty(): return
	q.want = clampf(v, 0.0, 1.5)
	q.secs = maxf(0.05, secs)

var rite_until := INF

func _stacks(dt: float) -> void:
	if now > rite_until:
		rite_until = INF
		bed("rite_wind", 0.0)
		for n: String in RISE: layer("rite." + n, 0.0, 6.0)
	for group: String in stacks.keys():
		var s: Dictionary = stacks[group]
		var any := false
		if s.a == null and not mute:      # they begin when all of them have been read
			var L := []
			for n: String in s.parts: L.append(_song({"set": "new", "f": index.new.layers[group][n].f}))
			if L.has(null): continue
			s.s = AudioStreamSynchronized.new()
			s.s.stream_count = L.size()
			for i in L.size():
				s.s.set_sync_stream(i, L[i])
				s.s.set_sync_stream_volume(i, -80.0)
			s.a = AudioStreamPlayer.new()
			s.a.stream = s.s
			s.a.bus = "Music"
			add_child(s.a)
			s.a.play()
		for n: String in s.parts:
			var q: Dictionary = s.parts[n]
			q.v = move_toward(q.v, q.want, dt / q.secs)
			if s.s: s.s.set_sync_stream_volume(q.i, _db(sin(minf(q.v, 1.0) * PI / 2.0) * maxf(1.0, q.v) * float(q.g)))
			if q.v > 0.0 or q.want > 0.0: any = true
		if any: continue
		if s.a:
			s.a.stop()
			s.a.queue_free()
		if group == "raid": for n: String in s.parts: streams.erase("new/" + index.new.layers.raid[n].f)      # twenty megabytes that are not wanted again for a long while
		stacks.erase(group)
		rest_to = maxf(rest_to, now + _rest(30.0, 70.0))      # and no quiet piece on top of what has just been

# ------------------------------------------------------------------ the raid's music

## Ten layers of one round in one pulse, and how loud each is where the raid has come, from cold to hot (studios/sound/tools/warsong.py makes them; Robin, 2026-12-29: "epic raiding music ... Something with drums that gets
## you worked up and excited"). near: he comes, and nobody knows; up: the cry has gone; storm: they are at each other; ours: nobody is left to stop him; home: laden, to the ship; down: he lies there.
const RAID := {
	"near": {"drone": [0.9, 1.0], "heart": [0.5, 1.0], "run": [0.0, 0.3]},
	"up": {"drone": [1.0, 1.0], "heart": [0.9, 0.7], "war": [0.72, 0.85], "run": [0.35, 0.6], "shields": [0.0, 0.5]},
	"storm": {"drone": [0.8, 0.8], "heart": [0.5, 0.5], "war": [0.95, 1.0], "run": [0.7, 1.0], "thunder": [0.55, 1.0], "shout": [0.6, 1.0], "shields": [0.7, 1.0]},
	"ours": {"drone": [1.0, 1.0], "heart": [1.0, 0.7], "war": [0.42, 0.8], "run": [0.0, 0.75], "shields": [0.0, 0.5]},
	"home": {"drone": [0.8, 0.8], "heart": [0.4, 0.4], "war": [0.85, 1.0], "run": [0.95, 1.0], "thunder": [0.0, 0.8], "shout": [0.35, 0.9], "shields": [0.7, 1.0]},
	"down": {"drone": [1.0, 1.0], "heart": [0.9, 0.9]}}
## Who has the tune, a phrase at a time, never the same twice running: the bowed harp, the horns, the men. An empty one is the drums alone.
const TUNES := {"near": [[], ["harpa"], ["lur"]], "down": [[]], "up": [["harpa"], ["lur"], ["men"], ["harpa", "lur"]], "storm": [["men", "harpa"], ["men", "lur"], ["harpa", "lur"], ["harpa", "lur", "men"], ["men"]],
	"ours": [["men"], ["lur"], ["harpa"], []], "home": [["harpa"], ["harpa", "men"], ["men"], ["harpa", "lur"]]}
const HUSHED := {"near": 0.2}         ## a tune there is only as if from far off
const SOONER := {"storm": 0.9, "down": 0.35, "home": 1.4}      ## seconds until a layer is there; the others: 3.2
const TIRED := [70.0, 200.0]      ## when nobody has been at him for so long the drums step back, by the second they are at half: a long raid is not one long din

var war := {}              ## {at: the state, heat, since: when somebody was at him last, set: whose tune it is, phrase, end: the ending's player}

static func raid(state: String, heat := 0.0) -> void:
	if it: it._raid(state, clampf(heat, 0.0, 1.0))

func _raid(state: String, heat: float) -> void:
	if state in ["won", "lost"]:
		if war.size() and not war.has("end"): _raid_ends(state)
		return
	if state == "":
		if war.is_empty() or war.has("end"): return      # what ends by itself is let be
		_raid_gone(4.0)
		return
	if war.has("end"): _raid_gone(1.5)      # a new one begins while the last one rings
	if war.is_empty():
		war = {"at": "", "heat": 0.0, "since": now, "set": [], "phrase": -1}
		held.raid = true
	if state in ["storm", "down"] or heat > 0.3 and state != "near" or state != war.at and not (state == "up" and war.at == "storm"): war.since = now
	war.heat = heat
	if state != war.at:
		if logging: _note("raid." + state, "music", 1.0)
		if war.at == "" or not war.set in TUNES[state]: war.set = _whose(state)      # who has the tune sings his phrase to its end, if it belongs there too
		war.at = state

func _whose(state: String) -> Array:
	if state == "near" and war.at != "near": return []      # the first phrase of it is only the heart
	var L: Array = TUNES[state].filter(func(q: Array) -> bool: return q != war.set)
	return L.pick_random() if L.size() else TUNES[state][0]

func _raid_gone(secs: float) -> void:
	if war.has("end") and is_instance_valid(war.end): war.end.queue_free()
	war = {}
	held.erase("raid")
	for n: String in stacks.get("raid", {}).get("parts", {}): _layer("raid", n, 0.0, secs)

## Where the round is: [seconds since the last bar began, how long a bar is, which phrase]. Nothing while it does not sound.
func _bar() -> Array:
	var s: Dictionary = stacks.get("raid", {})
	if s.get("a") == null or not s.a.playing: return []
	var q: Dictionary = index.new.pulse.raid
	var bar: float = 240.0 / q.bpm
	var at: float = s.a.get_playback_position()
	return [fmod(at, bar), bar, int(at / bar / q.phrase)]

func _raid_tick() -> void:
	if war.is_empty(): return
	if war.has("end"):
		var a: AudioStreamPlayer = war.end
		if not is_instance_valid(a) or not a.playing: _raid_gone(0.5)
		elif war.cut >= 0.0 and a.get_playback_position() >= war.cut - 0.02:      # its first bar leads over: now it is alone
			war.cut = -1.0
			for n: String in stacks.get("raid", {}).get("parts", {}): _layer("raid", n, 0.0, 0.1 if n != "drone" else 1.5)
		return
	if war.has("ends"):
		_raid_ends(war.ends)
		return
	var b := _bar()
	if b.size() and b[2] != war.phrase:      # a new phrase: somebody else has the tune
		if war.phrase >= 0: war.set = _whose(war.at)
		war.phrase = b[2]
	var weary: float = 1.0 - 0.5 * clampf((now - war.since - TIRED[0]) / (TIRED[1] - TIRED[0]), 0.0, 1.0)
	var secs: float = SOONER.get(war.at, 3.2)
	for n: String in index.new.get("layers", {}).get("raid", {}):
		var k: Array = RAID[war.at].get(n, [0.0, 0.0])
		var v: float = lerpf(k[0], k[1], war.heat)
		if n in ["harpa", "lur", "men"]: v = 0.0 if not n in war.set else HUSHED.get(war.at, 1.0 if weary > 0.8 else 0.8)
		elif n in ["war", "run", "shields", "thunder", "shout"] or n == "heart" and war.at == "near": v *= weary      # he may go bent among them for ten minutes
		_layer("raid", n, v, secs if v > 0.0 else maxf(secs, 2.2) if war.at != "down" else 0.5)

## Its last bar: a roll that leads into the end, laid over what sounds just where the bar stands; at the next one everything else is still.
func _raid_ends(how: String) -> void:
	var e: Dictionary = index.new.get("music", {}).get("raid@" + how, {})
	var b := _bar()
	if mute or e.is_empty() or b.is_empty():
		if logging: _note("raid." + how, "music", 1.0)
		_raid_gone(3.0)
		return
	var song: AudioStream = _song({"set": "new", "f": e.f, "rest": 1})
	war.ends = how
	if song == null or b[0] > b[1] * 0.55: return      # not read yet, or too late in this bar: the next one
	var a := AudioStreamPlayer.new()
	a.stream = song
	a.bus = "Music"
	a.volume_db = _db(float(e.g))
	add_child(a)
	a.play(b[0])
	if logging: _note("raid." + how, "music", 1.0)
	war.end = a
	war.cut = b[1]


var left_of := 1.0         ## how much is left of the world's own sounds
var left_to := 1.0
var left_secs := 1.0
var left_until := 0.0

## Wind, leaves, sea, birds, all that goes on by itself sinks to so much of itself. It comes back by itself after a minute, whatever happens.
static func quiet(v: float, secs := 1.0) -> void:
	if it == null: return
	it.left_to = clampf(v, 0.0, 1.0)
	it.left_secs = maxf(0.05, secs)
	it.left_until = it.now + 60.0

func _quiet(dt: float) -> void:
	if left_to < 1.0 and now > left_until: quiet(1.0, 6.0)
	if left_of == left_to: return
	left_of = move_toward(left_of, left_to, dt / left_secs)
	_volumes()


var hush := 1.0
var hush_to := 1.0

## The fades go by the clock, also while the game stands still in its menu.
func _process(dt: float) -> void:
	if not logging: run(dt)

func run(dt: float) -> void:
	now += dt
	_collect()
	_listen()
	if hush != hush_to:
		hush = move_toward(hush, hush_to, dt * 4.0)
		AudioServer.set_bus_volume_db(0, _db(loud / 0.8 * hush))
	if mute and not logging: return
	_answer()
	dt = minf(dt, 0.05)
	_ambience(dt)
	_beds(dt)
	_stacks(dt)
	_quiet(dt)
	_music(dt)

## Everything hushes while another window is in front.
func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT: hush_to = 0.0
	elif w == NOTIFICATION_APPLICATION_FOCUS_IN: hush_to = 1.0

static func wake() -> void:
	if it: it.hush_to = 1.0


# ------------------------------------------------------------------ for the menu

## How loud: "effects" what is done, "world" the place, "music"; 0 to 1.
static func volume(kind: String, v: float) -> void:
	vol[kind] = clampf(v, 0.0, 1.0)
	_volumes()
	if it and kind == "music": it.rest_to = minf(it.rest_to, it.now + 1.0)      # so there is something to hear while he sets it

static func _volumes() -> void:
	for k: String in vol:
		var b := AudioServer.get_bus_index(k.capitalize())
		if b >= 0:
			AudioServer.set_bus_volume_db(b, _db(vol[k] * (it.left_of if it and k == "world" else 1.0)))
			AudioServer.set_bus_mute(b, vol[k] <= 0.001)

## Old or new for all effects or for all music: choose("effects", "old"). For music also "whole": the new songs from end to end, instead of the pieces that come and go.
static func choose(kind: String, set_: String) -> void:
	pick[kind] = set_
	if it and kind == "music": it.rest_to = minf(it.rest_to, it.now + 1.0)
	_chosen()

## For one sound or one song by itself: choose_one("chop", "old"), choose_one("song:day", "new@birch"); "" follows the whole again.
static func choose_one(name_: String, variant: String) -> void:
	if variant == "": pick.one.erase(name_)
	else: pick.one[name_] = variant
	_chosen()

static func _chosen() -> void:
	if not it: return
	if not it.mute: it._ahead()
	for n: String in it.beds:      # what goes on goes on in its new voice
		var b: Dictionary = it.beds[n]
		var e := it._entry("sounds", n)
		if e.key != b.e.key:
			b.e = e
			b.a.stop()
			b.a.stream = it._stream(e)

## What there is to choose between, for the menu:
## {"effects": {"now", "of"}, "music": {"now", "of"},
##  "songs": [{"id": "song:day", "name", "now", "of": [[variant, words], ...]}], "sounds": [{"id": "chop", "name", "group", "now", "of"}]}
## `now` is "" where it follows the whole.
static func choices() -> Dictionary:
	var c := {"effects": {"now": pick.effects, "of": SETS}, "music": {"now": pick.music, "of": ["new", "whole", "old"]}, "songs": [], "sounds": []}
	if not it: return c
	for p: String in PLACES + ELSEWHERE:
		if p == "fight" and not FIGHT_MUSIC or p == "raid": continue      # the raid's is made of layers, and has only its two endings here
		var of := []
		for s: String in SETS:
			for k: String in it.index[s].music:
				if k == p or k.begins_with(p + "@"): of.append([s + ("@" + k.split("@")[1] if k.contains("@") else ""), it.index[s].music[k].name])
		var now_: String = pick.one.get("song:" + p, "new@whole" if pick.music == "whole" and it.index.new.music.has(p + "@whole") else "")
		if of.size(): c.songs.append({"id": "song:" + p, "name": it.words.get("song:" + p, ["", p])[1], "now": now_, "of": of})
	var seen := {}
	for n: String in it.words:      # in the order of names.json
		if not n.begins_with("song:"): seen[n] = true
	for s: String in SETS:
		for k: String in it.index[s].sounds: seen[k.split("@")[0]] = true
	for n: String in seen:
		var of := []
		for s: String in SETS:
			for k: String in it.index[s].sounds:
				if k == n or k.begins_with(n + "@"): of.append([s + ("@" + k.split("@")[1] if k.contains("@") else ""), s + (", " + it.index[s].sounds[k]["as"] if it.index[s].sounds[k].has("as") else " " + k.split("@")[1] if k.contains("@") else "")])
		var w: Array = it.words.get(n, ["Other", n])
		if of.size(): c.sounds.append({"id": n, "group": w[0], "name": w[1], "now": pick.one.get(n, ""), "of": of})
	return c

## The menu lets him hear one: a sound once; a song from now on, until hear("") is called.
static func hear(name_: String, variant := "") -> void:
	if not it: return
	if name_ == "": it.taste = []
	elif name_.begins_with("song:"): it.taste = [name_.substr(5), variant]
	else:
		var e := it._look("sounds", name_, variant if variant else pick.one.get(name_, pick.effects))
		if e.size() and not it.mute:
			if e.has("loop"): e = {"f": e.f, "g": minf(1.0, float(e.g) * 0.3), "set": e.set, "key": e.key}
			it._play(e, 1.0, 1.0)

## Everything the menu may change, as one dictionary, and back.
static func settings() -> Dictionary: return {"pick": pick.duplicate(true), "volume": vol.duplicate()}

static func set_settings(d: Dictionary) -> void:
	for k: String in ["effects", "music"]:
		if d.get("pick", {}).get(k, "") in SETS + (["whole"] if k == "music" else []): pick[k] = d.pick[k]
	if d.get("pick", {}).get("one") is Dictionary: pick.one = d.pick.one.duplicate()
	for k: String in vol:
		if d.get("volume", {}).has(k): vol[k] = clampf(float(d.volume[k]), 0.0, 1.0)
	_volumes()
	_chosen()

## The section [sound] of user://settings.cfg; the rest of the file is the menu's and is left as it is.
static func load_settings() -> void:
	var c := ConfigFile.new()
	var d := {}
	if c.load(CFG) == OK: d = {"pick": c.get_value("sound", "pick", {}), "volume": c.get_value("sound", "volume", {})}
	set_settings(d)

static func save_settings() -> void:
	if Main.it and Main.it.args.has("quiet"): return   # a run by script leaves the player's own choices alone
	var c := ConfigFile.new()
	c.load(CFG)
	c.set_value("sound", "pick", pick)
	c.set_value("sound", "volume", vol)
	c.save(CFG)
