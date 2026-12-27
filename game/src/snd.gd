class_name Snd
extends Node
## The sounds: say(name, how loud, how high). Names and loudness in data/snd/index.json.

static var it: Snd
var J: Dictionary
var bufs := {}
var last := {}
var pool: Array[AudioStreamPlayer] = []
var turn := 0
var loud := 0.8
var day: AudioStreamPlayer
var sea: AudioStreamPlayer
var mute := false

func _ready() -> void:
	it = self
	J = Data.json("snd/index.json")
	for n: String in J:
		bufs[n] = []
		for i in int(J[n].n): bufs[n].append(_mp3("snd/%s_%d.mp3" % [n, i]))
	for i in 24:
		var a := AudioStreamPlayer.new()
		add_child(a)
		pool.append(a)
	day = _bed("day.mp3")
	sea = AudioStreamPlayer.new()
	sea.stream = _wash()
	sea.volume_db = -80.0
	add_child(sea)
	if not mute: sea.play()

func _mp3(f: String) -> AudioStreamMP3:
	var s := AudioStreamMP3.new()
	s.data = FileAccess.get_file_as_bytes(Data.DIR + f)
	return s

func _bed(f: String) -> AudioStreamPlayer:
	var a := AudioStreamPlayer.new()
	if FileAccess.file_exists(Data.DIR + f):
		var s := _mp3(f)
		s.loop = true
		a.stream = s
	a.volume_db = -22.0
	add_child(a)
	if a.stream and not mute: a.play()
	return a

## The sea against the shore: a soft hiss, made here; it swells with each wave (tick).
func _wash() -> AudioStreamWAV:
	var n := 22050 * 4
	var b := PackedByteArray()
	b.resize(n * 2)
	var p1 := 0.0
	var p2 := 0.0
	var first := PackedFloat32Array()
	var all := PackedFloat32Array()
	for i in n + 4000:
		var w := randf() * 2.0 - 1.0
		p1 = p1 * 0.92 + w * 0.08
		p2 = p2 * 0.99 + w * 0.01
		all.append(p1 * 1.5 + p2 * 5.0)
	for i in n:
		var v := all[i]
		if i < 4000:
			var u := i / 4000.0
			v = v * sqrt(u) + all[n + i] * sqrt(1.0 - u)
		b.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 20000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = 22050
	s.data = b
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_end = n
	return s

## How near the shore he is, and how the waves stand there.
func tick(coast: float, wave: float, night: float) -> void:
	var v := clampf(1.0 - (coast - 3.0) / 45.0, 0.0, 1.0)
	sea.volume_db = linear_to_db(maxf(0.0001, v * v * (0.10 + 0.10 * wave) * loud))
	if day: day.volume_db = linear_to_db(maxf(0.0001, 0.10 * loud * (1.0 - night)))

static func say(n: String, v := 1.0, rate := 1.0) -> void:
	if it: it._say(n, v, rate)

func _say(n: String, v: float, rate: float) -> void:
	if mute or loud <= 0.0 or not bufs.has(n) or bufs[n].is_empty(): return
	var L: Array = bufs[n]
	var i := randi() % L.size()
	if L.size() > 1 and i == last.get(n, -1): i = (i + 1) % L.size()
	last[n] = i
	var a := pool[turn]
	turn = (turn + 1) % pool.size()
	a.stream = L[i]
	a.pitch_scale = rate * randf_range(0.95, 1.05)
	a.volume_db = linear_to_db(minf(1.4, v * float(J[n].g)) * loud)
	a.play()
