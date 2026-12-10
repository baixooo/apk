extends Node
## Autoload: toda a audio e sintetizada por codigo (sem arquivos externos), em uma thread.

const RATE = 16000
var streams: Dictionary = {}
var pool: Array = []
var music_player: AudioStreamPlayer
var _thread: Thread
var _pending_music := ""
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in ["Music", "SFX"]:
		if AudioServer.get_bus_index(n) == -1:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, n)
			AudioServer.set_bus_send(i, "Master")
	for i in 10:
		var pl := AudioStreamPlayer.new()
		pl.bus = "SFX"
		add_child(pl)
		pool.append(pl)
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	_thread = Thread.new()
	_thread.start(_build)
	apply_settings()

func _exit_tree() -> void:
	if _thread and _thread.is_started():
		_thread.wait_to_finish()

func apply_settings() -> void:
	var s: Dictionary = Save.data.settings
	var mi := AudioServer.get_bus_index("Music")
	var si := AudioServer.get_bus_index("SFX")
	if mi >= 0:
		AudioServer.set_bus_volume_db(mi, linear_to_db(maxf(0.0001, float(s.music))))
	if si >= 0:
		AudioServer.set_bus_volume_db(si, linear_to_db(maxf(0.0001, float(s.sfx))))

func play(name: String, vol_db: float = 0.0, pitch: float = 1.0) -> void:
	if not streams.has(name):
		return
	for pl in pool:
		if not pl.playing:
			pl.stream = streams[name]
			pl.volume_db = vol_db
			pl.pitch_scale = pitch
			pl.play()
			return

func music(name: String) -> void:
	_pending_music = name
	if not streams.has(name):
		return
	if music_player.stream == streams[name] and music_player.playing:
		return
	music_player.stream = streams[name]
	music_player.volume_db = -6.0
	music_player.play()

func voice3d(char_id: String, at: Node3D, count: int = 3) -> void:
	if not streams.has("blip") or at == null:
		return
	var pitch: float = CharacterDB.CHARS[char_id].pitch
	var pl := AudioStreamPlayer3D.new()
	pl.stream = streams["blip"]
	pl.bus = "SFX"
	pl.unit_size = 6.0
	pl.max_distance = 20.0
	at.add_child(pl)
	for i in count:
		pl.pitch_scale = pitch * randf_range(0.85, 1.25)
		pl.play()
		await get_tree().create_timer(0.09).timeout
		if not is_instance_valid(pl):
			return
	pl.queue_free()

# ---------- geracao ----------
func _wav(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	var b := PackedByteArray()
	b.resize(samples.size() * 2)
	for i in samples.size():
		b.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 30000.0))
	s.data = b
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = samples.size()
	return s

func _tone(f0: float, f1: float, dur: float, vol: float = 0.5, decay: float = 6.0, wave: int = 0) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph := 0.0
	for i in n:
		var t := float(i) / n
		var f := lerpf(f0, f1, t)
		ph += TAU * f / RATE
		var v := sin(ph)
		if wave == 1:
			v = 1.0 if sin(ph) > 0 else -1.0
			v *= 0.6
		elif wave == 2:
			v = sin(ph) + 0.5 * sin(ph * 2.0) + 0.25 * sin(ph * 3.0)
			v *= 0.6
		out[i] = v * vol * exp(-decay * t) * minf(1.0, float(i) / 80.0)
	return out

func _noise(dur: float, vol: float = 0.5, decay: float = 8.0, lp: float = 0.3) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var last := 0.0
	for i in n:
		var t := float(i) / n
		last = lerpf(last, _rng.randf_range(-1.0, 1.0), lp)
		out[i] = last * vol * exp(-decay * t)
	return out

func _mix(a: PackedFloat32Array, b: PackedFloat32Array, offset: int = 0) -> PackedFloat32Array:
	var n := maxi(a.size(), b.size() + offset)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var v := 0.0
		if i < a.size():
			v += a[i]
		var j := i - offset
		if j >= 0 and j < b.size():
			v += b[j]
		out[i] = v
	return out

func _seq(notes: Array, dur: float, vol: float = 0.4, decay: float = 5.0, wave: int = 0) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var step := int(dur * RATE)
	for i in notes.size():
		out = _mix(out, _tone(notes[i], notes[i], dur * 1.6, vol, decay, wave), i * step)
	return out

func _pad_loop(freqs: Array, secs: int, plucks: Array, pulse_bpm: float, vol: float) -> PackedFloat32Array:
	var n := secs * RATE
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / RATE
		var v := 0.0
		for f in freqs:
			var ff := roundf(float(f) * secs) / secs
			v += sin(TAU * ff * t) * 0.5 + sin(TAU * ff * 2.0 * t) * 0.12
		var lfo := 0.6 + 0.4 * sin(TAU * t / secs * 2.0)
		out[i] = v * lfo * vol / freqs.size()
	for k in plucks.size():
		var at: float = plucks[k][0]
		var f: float = plucks[k][1]
		var tn := _tone(f, f, 2.2, 0.22, 3.0, 2)
		for i in tn.size():
			var idx := (int(at * RATE) + i) % n
			out[idx] += tn[i]
			out[(idx + int(0.38 * RATE)) % n] += tn[i] * 0.4
	if pulse_bpm > 0.0:
		var beat := 60.0 / pulse_bpm
		var b := 0.0
		while b < secs:
			for h in [0.0, 0.28]:
				var th := _tone(60, 38, 0.22, 0.55, 9.0)
				for i in th.size():
					var idx := (int((b + h) * RATE) + i) % n
					out[idx] += th[i]
			b += beat * 2.0
	return out

func _build() -> void:
	_rng.randomize()
	var d: Dictionary = {}
	d["click"] = _wav(_mix(_tone(900, 600, 0.06, 0.4, 10.0, 1), _noise(0.03, 0.2, 10.0)))
	d["back"] = _wav(_tone(500, 300, 0.1, 0.4, 8.0, 1))
	d["blip"] = _wav(_tone(330, 300, 0.07, 0.45, 5.0, 2))
	d["bite"] = _wav(_mix(_noise(0.18, 0.7, 12.0, 0.5), _tone(180, 90, 0.15, 0.4, 8.0)))
	d["swallow"] = _wav(_tone(220, 70, 0.3, 0.5, 4.0))
	d["rot"] = _wav(_mix(_noise(0.7, 0.6, 3.5, 0.12), _tone(110, 45, 0.7, 0.6, 3.0, 1)))
	d["good"] = _wav(_seq([523.0, 659.0, 784.0], 0.09, 0.35, 5.0))
	d["hurt"] = _wav(_mix(_tone(120, 40, 0.5, 0.8, 5.0), _noise(0.4, 0.5, 6.0, 0.2)))
	d["heal"] = _wav(_seq([392.0, 494.0, 587.0, 784.0], 0.08, 0.3, 4.0))
	d["shield"] = _wav(_mix(_tone(1200, 1200, 0.5, 0.3, 6.0), _tone(1800, 1800, 0.5, 0.2, 7.0)))
	d["shake"] = _wav(_noise(0.7, 0.45, 2.0, 0.55))
	d["tick"] = _wav(_tone(1400, 1400, 0.03, 0.3, 14.0, 1))
	d["win"] = _wav(_seq([392.0, 494.0, 587.0, 784.0, 988.0], 0.13, 0.35, 3.0, 2))
	d["lose"] = _wav(_seq([330.0, 294.0, 247.0, 196.0, 147.0], 0.22, 0.4, 2.0, 2))
	d["heartbeat"] = _wav(_mix(_tone(70, 40, 0.2, 0.9, 9.0), _tone(60, 35, 0.2, 0.7, 9.0), int(0.22 * RATE)))
	d["achievement"] = _wav(_seq([784.0, 988.0, 1175.0, 1568.0], 0.07, 0.3, 3.0))
	d["whoosh"] = _wav(_noise(0.3, 0.35, 4.0, 0.15))
	d["creak"] = _wav(_tone(90, 140, 0.6, 0.35, 2.0, 1))
	d["item"] = _wav(_seq([660.0, 880.0], 0.07, 0.35, 5.0))
	d["music_menu"] = _wav(_pad_loop([110.0, 164.8, 196.0], 12, [[1.0, 440.0], [4.0, 392.0], [6.5, 329.6], [9.0, 261.6]], 0.0, 0.5), true)
	d["music_match"] = _wav(_pad_loop([73.4, 110.0, 130.8], 12, [[2.0, 220.0], [5.0, 196.0], [8.0, 174.6], [10.5, 207.7]], 40.0, 0.5), true)
	d["music_story"] = _wav(_pad_loop([98.0, 146.8, 185.0], 12, [[0.5, 392.0], [3.5, 370.0], [7.0, 293.7], [9.5, 349.2]], 0.0, 0.45), true)
	call_deferred("_ready_streams", d)

func _ready_streams(d: Dictionary) -> void:
	streams = d
	if _pending_music != "":
		music(_pending_music)
