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
var _music_player: AudioStreamPlayer
var _music_fade: Tween
var _music_streams: Dictionary = {}
var _current_music: String = ""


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
	_streams["venom_roar"] = _make_sweep(92.0, 28.0, 0.82, 0.42)
	_streams["comic_impact"] = _make_sweep(108.0, 24.0, 0.18, 0.82)
	_streams["wind_rush"] = _make_sweep(1480.0, 185.0, 0.34, 0.58)
	_streams["metal_crash"] = _make_sweep(310.0, 48.0, 0.46, 0.62)
	_streams["web_snap"] = _make_sweep(1120.0, 460.0, 0.12, 0.22)
	_streams["resonance"] = _make_sweep(320.0, 980.0, 0.42, 0.22)
	_streams["pulse_hit"] = _make_sweep(190.0, 42.0, 0.26, 0.50)
	_streams["vibration_shot"] = _make_sweep(1320.0, 280.0, 0.30, 0.18)
	_streams["shockwave"] = _make_sweep(96.0, 28.0, 0.55, 0.55)
	_streams["charge_up"] = _make_sweep(160.0, 1180.0, 0.46, 0.10)
	_streams["gauntlet_hit"] = _make_sweep(240.0, 54.0, 0.20, 0.62)
	_streams["energy_overload"] = _make_sweep(70.0, 900.0, 0.70, 0.35)

	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.volume_db = -25.0
	add_child(_ambience_player)
	_ambience_streams["city"] = _make_ambient_loop("city")
	_ambience_streams["lab"] = _make_ambient_loop("lab")
	_ambience_streams["containment"] = _make_ambient_loop("containment")
	_ambience_streams["power_plant"] = _make_ambient_loop("power_plant")
	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = -20.0
	add_child(_music_player)
	_music_streams["heroic_city"] = _make_music_theme("heroic_city")
	_music_streams["venom_hunt"] = _make_music_theme("venom_hunt")
	_music_streams["venom_battle"] = _make_music_theme("venom_battle")
	_music_streams["echo"] = _make_music_theme("echo")
	_music_streams["shocker_story"] = _make_music_theme("shocker_story")
	_music_streams["shocker_battle"] = _make_music_theme("shocker_battle")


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


func set_music_theme(theme_name: String) -> void:
	if theme_name == "none":
		_current_music = ""
		if is_instance_valid(_music_fade) and _music_fade.is_running():
			_music_fade.kill()
		if is_instance_valid(_music_player):
			_music_player.stop()
		return
	if not _music_streams.has(theme_name) or not is_instance_valid(_music_player):
		return
	if _current_music == theme_name and _music_player.playing:
		return
	_current_music = theme_name
	if is_instance_valid(_music_fade) and _music_fade.is_running():
		_music_fade.kill()
	_music_player.stop()
	_music_player.stream = _music_streams[theme_name]
	var target_volume := -20.0 if theme_name == "heroic_city" else (-22.0 if theme_name == "venom_hunt" else (-21.0 if theme_name == "echo" else (-21.0 if theme_name == "shocker_story" else (-17.0 if theme_name == "shocker_battle" else -18.0))))
	_music_player.volume_db = -36.0
	_music_player.play()
	_music_fade = create_tween()
	_music_fade.tween_property(_music_player, "volume_db", target_volume, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _make_music_theme(theme_name: String) -> AudioStreamWAV:
	# Original, loop-safe 8-bar comic action cue synthesized at runtime.
	var tempo := 116.0 if theme_name == "heroic_city" else (100.0 if theme_name == "echo" else (112.0 if theme_name == "shocker_story" else (132.0 if theme_name == "shocker_battle" else (108.0 if theme_name == "venom_hunt" else 126.0))))
	var duration := 32.0 * 60.0 / tempo
	var count := int(float(MIX_RATE) * duration)
	var pcm := PackedByteArray()
	pcm.resize(count * 2)
	var dark := theme_name != "heroic_city"
	var roots: Array = [55.0, 65.41, 49.0, 73.42] if not dark else ([65.41, 58.27, 61.74, 55.0] if theme_name == "echo" else ([73.42, 82.41, 65.41, 87.31] if theme_name == "shocker_battle" else ([61.74, 65.41, 58.27, 73.42] if theme_name == "shocker_story" else [55.0, 51.91, 49.0, 46.25])))
	var melody := [1.0, 1.25, 1.5, 1.25, 1.78, 1.5, 1.25, 1.12]
	var beat_duration := 60.0 / tempo
	for i in range(count):
		var t := float(i) / float(MIX_RATE)
		var beat_index := int(floor(t / beat_duration))
		var beat_phase := fposmod(t / beat_duration, 1.0)
		var bar_index := int(floor(float(beat_index) / 4.0)) % 4
		var root_hz: float = roots[bar_index]
		var step := beat_index % 8
		var bass := sin(TAU * root_hz * 0.5 * t) * 0.22
		bass += sin(TAU * root_hz * t) * 0.10
		var chord_third := root_hz * (1.26 if theme_name == "echo" else (1.25 if theme_name == "shocker_battle" else (1.22 if theme_name == "shocker_story" else (1.20 if dark else 1.25))))
		var chord_fifth := root_hz * 1.50
		var pad := sin(TAU * chord_third * t) * 0.055
		pad += sin(TAU * chord_fifth * t) * 0.045
		pad += sin(TAU * root_hz * 2.0 * t) * 0.025
		var note_env := exp(-beat_phase * (3.4 if not dark else 2.6))
		var note_hz: float = root_hz * 2.0 * float(melody[step])
		var pluck := sin(TAU * note_hz * t) * note_env * (0.10 if not dark else 0.075)
		pluck += sin(TAU * note_hz * 2.01 * t) * note_env * 0.018
		var kick_env := exp(-beat_phase * 15.0)
		var kick := sin(TAU * (58.0 - 20.0 * beat_phase) * beat_phase) * kick_env * (0.34 if theme_name == "venom_battle" else (0.30 if theme_name == "shocker_battle" else (0.18 if theme_name == "echo" else 0.25)))
		var snare := 0.0
		if beat_index % 4 == 1 or beat_index % 4 == 3:
			var snare_env := exp(-beat_phase * 24.0)
			snare = (sin(TAU * 183.0 * beat_phase) + sin(TAU * 271.0 * beat_phase) * 0.45) * snare_env * 0.075
		var hat_phase := fposmod(t / (beat_duration * 0.5), 1.0)
		var hat := sin(TAU * (1900.0 + 140.0 * sin(t * 3.0)) * t) * exp(-hat_phase * 42.0) * 0.025
		var accent := sin(TAU * root_hz * 4.0 * t) * (0.025 if theme_name == "venom_battle" else (0.028 if theme_name == "shocker_battle" else 0.012))
		var raw := bass + pad + pluck + kick + snare + hat + accent
		if theme_name == "shocker_battle":
			raw += sin(TAU * note_hz * 3.0 * t) * exp(-beat_phase * 9.0) * 0.032
		elif theme_name == "shocker_story":
			raw += sin(TAU * root_hz * 6.0 * t) * (0.5 + 0.5 * sin(t * 7.0)) * 0.016
		var seam := clampf(minf(t / 0.08, (duration - t) / 0.08), 0.0, 1.0)
		var sample := int(clampf(raw * seam * 23500.0, -32768.0, 32767.0)) & 0xFFFF
		pcm[i * 2] = sample & 0xFF
		pcm[i * 2 + 1] = (sample >> 8) & 0xFF
	var wav := _build_wav(pcm)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = count
	return wav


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
		elif kind == "containment":
			raw = sin(phase * 34.0) * 0.12
			raw += sin(phase * 68.0 + 0.45) * 0.085
			raw += sin(phase * 102.0 + sin(phase * 0.2)) * 0.042
			raw += sin(phase * 193.0) * 0.018
			raw += sin(phase * 0.17) * 0.025
			raw += sin(phase * 0.37 + 0.8) * 0.012
		elif kind == "power_plant":
			raw = sin(phase * 50.0) * 0.14
			raw += sin(phase * 100.0 + 0.4) * 0.09
			raw += sin(phase * 150.0 + sin(phase * 0.3)) * 0.05
			raw += sin(phase * 300.0) * 0.022
			raw += sin(phase * 0.21) * 0.024
			raw += sin(phase * 0.47 + 1.1) * 0.014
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
	var stream := ResourceLoader.load(path) as AudioStream
	if stream == null:
		push_warning("Kenney WAV not found or could not be imported, using generated fallback: " + path)
		return fallback
	_kenney_loaded_assets += 1
	return stream


func _load_kenney_ogg(path: String, fallback: AudioStream) -> AudioStream:
	var stream := ResourceLoader.load(path) as AudioStream
	if stream == null:
		push_warning("Kenney OGG not found or could not be imported, using generated fallback: " + path)
		return fallback
	_kenney_loaded_assets += 1
	return stream
