extends SceneTree
## What Godot itself makes of a file, without playing it: decoded into a .f32 beside the scratch, across the loop's join too.
##   sh studios/sound/tools/test_snd.sh test_loop.gd      reads work/loop_in.txt: one file a line; writes work/loop_out/N.f32 (stereo, the mix rate)
func _initialize() -> void:
	var here := ProjectSettings.globalize_path("res://").path_join("../studios/sound/work/")
	DirAccess.make_dir_recursive_absolute(here + "loop_out")
	var i := 0
	print("rate ", AudioServer.get_mix_rate())
	for f: String in FileAccess.get_file_as_string(here + "loop_in.txt").split("\n", false):
		f = f.strip_edges()
		var s: AudioStream = load("res://src/snd.gd")._read(f.trim_prefix("res://sounds/"), f.contains("song_"))
		var p := s.instantiate_playback()
		var n := int(s.get_length() * AudioServer.get_mix_rate())
		if f.contains("song_"):      # two seconds before the join, two after it
			p.start(maxf(0.0, s.get_length() - 2.0))
			n = int(4 * AudioServer.get_mix_rate())
		else: p.start(0.0)
		var out := FileAccess.open(here + "loop_out/%d.f32" % i, FileAccess.WRITE)
		var t0 := Time.get_ticks_usec()
		var left := n
		while left > 0:
			var b := p.mix_audio(1.0, mini(left, 4096))
			if b.is_empty(): break
			out.store_buffer(b.to_byte_array())
			left -= b.size()
		print(i, " ", f, " length ", snappedf(s.get_length(), 0.0001), " ms ", (Time.get_ticks_usec() - t0) / 1000)
		i += 1
	quit()
