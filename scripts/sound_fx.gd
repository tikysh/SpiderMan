extends Node

const MIX_RATE := 22050
const POOL_SIZE := 10


var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next_idx: int = 0
var _ambience_player: AudioStreamPlayer
var _ambience_streams: Dictionary = {}
var _current_ambience: String = ""
var _kenney_loaded_assets: int = 0


func _ready() -> void:
	for i in range(POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.volume_db = -10.0
		add_child(player)
		_players.append(player)

	_streams["punch"] = _make_sweep(210.0, 70.0, 0.11, 0.45)
	_streams["heavy"] = _make_sweep(150.0, 42.0, 0.22, 0.65)
	_streams["thwip"] = _make_sweep(980.0, 320.0, 0.10, 0.28)
	_streams["repulsor"] = _make_sweep(1350.0, 420.0, 0.16, 0.12)
	_streams["unibeam"] = _make_sweep(420.0, 180.0, 0.48, 0.35)
	_streams["boom"] = _make_sweep(120.0, 32.0, 0.34, 0.85)
	_streams["hurt"] = _make_sweep(260.0, 95.0, 0.18, 0.25)
	_streams["sense"] = _make_sweep(920.0, 1480.0, 0.14, 0.0)
	_streams["pizza"] = _make_chime([523.25, 659.25, 783.99], 0.24)

	# Real CC0 one-shots from Kenney's UI, RPG and Impact sound packs.
	# Read the original bytes directly, independently of the editor import cache.
	_streams["dialogue_tick"] = _load_kenney_wav("res://assets/audio/kenney_dialogue_tick.wav", _make_sweep(1120.0, 760.0, 0.045, 0.04))
	_streams["cloth"] = _load_kenney_ogg("res://assets/audio/kenney_cloth_rustle.ogg", _make_sweep(420.0, 250.0, 0.16, 0.4))
	_streams["footstep"] = _load_kenney_ogg("res://assets/audio/kenney_footstep.ogg", _make_sweep(150.0, 70.0, 0.10, 0.65))
	_streams["door_open"] = _load_kenney_ogg("res://assets/audio/kenney_door_open.ogg", _make_sweep(240.0, 90.0, 0.22, 0.5))
	_streams["door_close"] = _load_kenney_ogg("res://assets/audio/kenney_door_close.ogg", _make_sweep(180.0, 60.0, 0.20, 0.55))
	_streams["glass_break"] = _load_kenney_ogg("res://assets/audio/kenney_glass_break.ogg", _make_sweep(660.0, 95.0, 0.26, 0.75))
	_streams["metal_clang"] = _load_kenney_ogg("res://assets/audio/kenney_metal_clang.ogg", _make_sweep(380.0, 85.0, 0.20, 0.58))

	# Short original cues that complement the recorded foley.
	_streams["web_swing"] = _make_sweep(760.0, 92.0, 0.42, 0.62)
	_streams["web_release"] = _make_sweep(360.0, 980.0, 0.19, 0.22)
	_streams["security_alert"] = _make_sweep(560.0, 940.0, 0.38, 0.06)
	_streams["symbiote"] = _make_sweep(125.0, 38.0, 0.76, 0.72)
	_streams["soft_transition"] = _make_sweep(520.0, 240.0, 0.32, 0.16)

	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.volume_db = -25.0
	add_child(_ambience_player)
	_ambience_streams["city"] = _make_ambient_loop("city")
	_ambience_streams["lab"] = _make_ambient_loop("lab")


func play_sfx(sfx_name: String, pitch_jitter: float = 0.08) -> void:
	play_story_sfx(sfx_name, pitch_jitter, -9.0)


func play_story_sfx(sfx_name: String, pitch_jitter: float = 0.05, volume_db: float = -9.0) -> void:
	if not _streams.has(sfx_name) or _players.is_empty():
		return
	var player := _players[_next_idx]
	_next_idx = (_next_idx + 1) % _players.size()
	player.stream = _streams[sfx_name]
	player.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	player.volume_db = volume_db
	player.play()


func set_story_ambience(ambience_name: String) -> void:
	if ambience_name == "none":
		_current_ambience = ""
		if is_instance_valid(_ambience_player):
			_ambience_player.stop()
		return
	if not _ambience_streams.has(ambience_name):
		return
	if _current_ambience == ambience_name and _ambience_player.playing:
		return
	_current_ambience = ambience_name
	_ambience_player.stream = _ambience_streams[ambience_name]
	_ambience_player.volume_db = -25.0 if ambience_name == "city" else -29.0
	_ambience_player.play()


func _make_sweep(start_freq: float, end_freq: float, dur: float, noise_mix: float) -> AudioStreamWAV:
	var count := int(float(MIX_RATE) * dur)
	var pcm := PackedByteArray()
	pcm.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(max(1, count - 1))
		var freq := lerpf(start_freq, end_freq, t)
		phase += TAU * freq / float(MIX_RATE)
		if phase >= TAU:
			phase -= TAU
		var tone := sin(phase)
		var noise := randf_range(-1.0, 1.0)
		var raw := lerpf(tone, noise, noise_mix)
		var env := (1.0 - t) * (1.0 - t)
		var sample := int(clampf(raw * env * 26000.0, -32768.0, 32767.0)) & 0xFFFF
		pcm[i * 2] = sample & 0xFF
		pcm[i * 2 + 1] = (sample >> 8) & 0xFF
	return _build_wav(pcm)


func _make_chime(notes: Array, dur: float) -> AudioStreamWAV:
	var count := int(float(MIX_RATE) * dur)
	var pcm := PackedByteArray()
	pcm.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(max(1, count - 1))
		var note_idx := mini(int(t * float(notes.size())), notes.size() - 1)
		var freq: float = float(notes[note_idx])
		phase += TAU * freq / float(MIX_RATE)
		if phase >= TAU:
			phase -= TAU
		var env := 1.0 - t * 0.7
		var sample := int(clampf(sin(phase) * env * 22000.0, -32768.0, 32767.0)) & 0xFFFF
		pcm[i * 2] = sample & 0xFF
		pcm[i * 2 + 1] = (sample >> 8) & 0xFF
	return _build_wav(pcm)


func _make_ambient_loop(kind: String) -> AudioStreamWAV:
	var duration := 4.0
	var count := int(float(MIX_RATE) * duration)
	var pcm := PackedByteArray()
	pcm.resize(count * 2)
	for i in range(count):
		var t := float(i) / float(MIX_RATE)
		var phase := TAU * t
		var raw := 0.0
		if kind == "city":
			raw = sin(phase * 52.0) * 0.16
			raw += sin(phase * 83.0 + 0.5) * 0.08
			raw += sin(phase * 171.0) * 0.025
			raw += sin(phase * 317.0 + 1.2) * 0.014
			raw += sin(phase * 0.25) * 0.018
		else:
			raw = sin(phase * 60.0) * 0.13
			raw += sin(phase * 120.0 + 0.8) * 0.055
			raw += sin(phase * 237.0) * 0.026
			raw += sin(phase * 311.0 + sin(phase * 0.25)) * 0.014
			raw += sin(phase * 0.5) * 0.014
		var sample := int(clampf(raw * 11000.0, -32768.0, 32767.0)) & 0xFFFF
		pcm[i * 2] = sample & 0xFF
		pcm[i * 2 + 1] = (sample >> 8) & 0xFF
	var wav := _build_wav(pcm)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = count
	return wav


func _build_wav(pcm: PackedByteArray) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = pcm
	return wav


func _load_kenney_wav(path: String, fallback: AudioStream) -> AudioStream:
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.is_empty():
		push_warning("Kenney WAV not found, using generated fallback: " + path)
		return fallback
	var stream := AudioStreamWAV.load_from_buffer(bytes)
	if stream == null:
		push_warning("Could not decode Kenney WAV, using generated fallback: " + path)
		return fallback
	_kenney_loaded_assets += 1
	return stream


func _load_kenney_ogg(path: String, fallback: AudioStream) -> AudioStream:
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.is_empty():
		push_warning("Kenney OGG not found, using generated fallback: " + path)
		return fallback
	var stream := AudioStreamOggVorbis.load_from_buffer(bytes)
	if stream == null:
		push_warning("Could not decode Kenney OGG, using generated fallback: " + path)
		return fallback
	_kenney_loaded_assets += 1
	return stream

