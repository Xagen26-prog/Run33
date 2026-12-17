extends Node
## Simple sound manager. All sounds are generated procedurally at startup
## and stored as AudioStreamWAV, so the project needs no audio assets.

const SAMPLE_RATE := 22050
const VOICES := 10

var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _streams: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_build_all()


func play(sound: StringName, pitch: float = 1.0, volume_db: float = 0.0) -> void:
	if not _streams.has(sound):
		return
	if _players.is_empty():
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[sound]
	p.pitch_scale = clampf(pitch, 0.3, 3.0)
	p.volume_db = volume_db
	p.play()


func _build_all() -> void:
	_streams[&"jump"] = _make(_tone(360.0, 700.0, 0.16, "triangle", 0.5, 4.0))
	_streams[&"walljump"] = _make(_tone(420.0, 860.0, 0.14, "triangle", 0.45, 4.5))
	_streams[&"vault"] = _make(_tone(300.0, 520.0, 0.12, "sine", 0.4, 5.0))
	_streams[&"coin"] = _make(_join(_tone(980.0, 1240.0, 0.07, "square", 0.22, 4.0), _tone(1480.0, 1760.0, 0.22, "sine", 0.42, 5.5)))
	_streams[&"stone"] = _make(_join(_join(_tone(660.0, 660.0, 0.1, "sine", 0.4, 2.0), _tone(990.0, 990.0, 0.1, "sine", 0.4, 2.0)), _tone(1320.0, 1760.0, 0.55, "sine", 0.45, 3.2)))
	_streams[&"glide"] = _make(_noise(0.35, 0.3, 2.2, 0.08))
	_streams[&"stomp"] = _make(_join(_tone(180.0, 70.0, 0.16, "triangle", 0.65, 4.0), _noise(0.12, 0.25, 6.0, 0.15)))
	_streams[&"hurt"] = _make(_join(_tone(320.0, 90.0, 0.4, "saw", 0.45, 2.5), _noise(0.2, 0.25, 5.0, 0.12)))
	_streams[&"break"] = _make(_noise(0.45, 0.5, 3.0, 0.18))
	_streams[&"pad"] = _make(_tone(220.0, 880.0, 0.3, "sine", 0.5, 2.0))
	_streams[&"gate"] = _make(_tone(90.0, 130.0, 0.5, "saw", 0.28, 1.0))
	_streams[&"checkpoint"] = _make(_tone(880.0, 880.0, 0.45, "sine", 0.35, 3.5))
	_streams[&"chest"] = _make(_join(_tone(300.0, 520.0, 0.18, "triangle", 0.4, 3.0), _tone(1040.0, 1560.0, 0.35, "sine", 0.4, 3.0)))
	_streams[&"win"] = _make(_arpeggio([523.25, 659.25, 783.99, 1046.5, 1318.5], 0.16, 0.55))
	_streams[&"fall"] = _make(_tone(640.0, 180.0, 0.35, "sine", 0.35, 2.2))


func _make(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	return stream


func _tone(freq_from: float, freq_to: float, duration: float, wave: String, volume: float, decay: float) -> PackedFloat32Array:
	var n := int(duration * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / float(n)
		var f := lerpf(freq_from, freq_to, t * t * (3.0 - 2.0 * t))
		phase += TAU * f / float(SAMPLE_RATE)
		var s := sin(phase)
		if wave == "triangle":
			s = (2.0 / PI) * asin(sin(phase))
		elif wave == "square":
			s = 1.0 if sin(phase) >= 0.0 else -1.0
		elif wave == "saw":
			s = fmod(phase / PI, 2.0) - 1.0
		var attack := minf(1.0, t * 30.0)
		var env := attack * exp(-decay * t)
		out[i] = s * env * volume
	return out


func _noise(duration: float, volume: float, decay: float, smooth: float) -> PackedFloat32Array:
	var n := int(duration * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var y := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	for i in n:
		var t := float(i) / float(n)
		var x := rng.randf_range(-1.0, 1.0)
		y += (x - y) * maxf(0.01, smooth * 6.0)
		var env := minf(1.0, t * 25.0) * exp(-decay * t)
		out[i] = y * env * volume * 3.0
	return out


func _join(a: PackedFloat32Array, b: PackedFloat32Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.append_array(a)
	out.append_array(b)
	return out


func _arpeggio(freqs: Array, note_time: float, tail: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for f in freqs:
		out.append_array(_tone(f, f, note_time, "triangle", 0.4, 2.0))
	out.append_array(_tone(float(freqs[freqs.size() - 1]), float(freqs[freqs.size() - 1]), tail, "sine", 0.4, 2.5))
	return out
