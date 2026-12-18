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
var _music_crossfade_player: AudioStreamPlayer
var _music_layer_player: AudioStreamPlayer
var _music_fade: Tween
var _music_layer_fade: Tween
var _music_streams: Dictionary = {}
var _music_layer_streams: Dictionary = {}
var _current_music: String = ""
var _music_intensity := 0.0
var _music_phase_intensity := 0.0
var _music_intensity_timer := 0.0
var _music_layer_target_db := -48.0

const MUSIC_SPECS: Dictionary = {
	"spider_main": {
		"tempo": 142.0, "roots": [50, 57, 59, 55], "thirds": [4, 4, 3, 4],
		"motif": [14, 17, 19, 21, 19, 17, 14, 12, 9, 12, 14, 17, 16, 14, 12, 9],
		"volume_db": -17.0, "drum_style": 0
	},
	"heroic_city": {
		"tempo": 122.0, "roots": [57, 52, 54, 50], "thirds": [4, 4, 3, 4],
		"motif": [9, 12, 14, 16, 14, 12, 9, 7, 9, 12, 14, 19, 16, 14, 12, 9],
		"volume_db": -20.0, "drum_style": 1
	},
	"street_combat": {
		"tempo": 154.0, "roots": [45, 41, 43, 48], "thirds": [3, 3, 4, 3],
		"motif": [12, 15, 17, 20, 17, 15, 12, 10, 8, 12, 15, 17, 15, 12, 10, 8],
		"volume_db": -16.0, "drum_style": 2
	},
	"iron_man": {
		"tempo": 128.0, "roots": [52, 48, 55, 50], "thirds": [3, 3, 4, 3],
		"motif": [19, 16, 14, 11, 14, 16, 19, 23, 21, 19, 16, 14, 16, 19, 21, 16],
		"volume_db": -18.0, "drum_style": 3
	},
	"venom_hunt": {
		"tempo": 108.0, "roots": [48, 43, 46, 41], "thirds": [3, 3, 3, 3],
		"motif": [7, 10, 12, 15, 12, 10, 7, 5, 3, 7, 10, 12, 10, 7, 5, 3],
		"volume_db": -22.0, "drum_style": 4
	},
	"venom_battle": {
		"tempo": 136.0, "roots": [50, 46, 48, 41], "thirds": [3, 3, 4, 3],
		"motif": [14, 12, 10, 7, 10, 12, 14, 17, 15, 14, 12, 10, 7, 10, 12, 14],
		"volume_db": -16.0, "drum_style": 4
	},
	"echo": {
		"tempo": 100.0, "roots": [55, 50, 53, 48], "thirds": [3, 3, 3, 3],
		"motif": [12, -1, 15, -1, 17, 15, -1, 12, 10, -1, 12, -1, 15, 12, -1, 10],
		"volume_db": -22.0, "drum_style": 5
	},
	"shocker_story": {
		"tempo": 112.0, "roots": [54, 50, 52, 45], "thirds": [3, 3, 3, 3],
		"motif": [6, 9, 13, 16, 13, 9, 6, 4, 1, 6, 9, 13, 11, 9, 6, 4],
		"volume_db": -21.0, "drum_style": 3
	},
	"shocker_battle": {
		"tempo": 132.0, "roots": [45, 48, 43, 50], "thirds": [3, 4, 3, 3],
		"motif": [12, 15, 19, 17, 15, 12, 10, 8, 7, 10, 12, 15, 17, 15, 12, 10],
		"volume_db": -16.0, "drum_style": 2
	},
	"kingpin": {
		"tempo": 104.0, "roots": [48, 43, 46, 41], "thirds": [3, 3, 3, 3],
		"motif": [3, 7, 10, 12, 10, 7, 3, 2, 0, 3, 7, 10, 8, 7, 3, 0],
		"volume_db": -19.0, "drum_style": 6
	},
	"kingpin_battle": {
		"tempo": 132.0, "roots": [45, 50, 43, 48], "thirds": [3, 3, 3, 4],
		"motif": [12, 15, 17, 20, 17, 15, 12, 10, 7, 10, 12, 15, 17, 15, 12, 8],
		"volume_db": -15.5, "drum_style": 6
	},
	"fisk_finale": {
		"tempo": 138.0, "roots": [43, 46, 41, 48], "thirds": [3, 4, 3, 3],
		"motif": [-1, 0, 7, 10, 8, 3, -1, 12, 10, 8, 7, 3, -1, 6, 8, 10],
		"volume_db": -14.8, "drum_style": 7
	}
}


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
	_streams["police_siren"] = _make_police_siren(0.9)
	_streams["evidence_pickup"] = _make_chime([659.25, 830.61, 987.77], 0.2)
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
	_streams["thunder"] = _make_thunder()

	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.volume_db = -25.0
	add_child(_ambience_player)
	_ambience_streams["city"] = _make_ambient_loop("city")
	_ambience_streams["lab"] = _make_ambient_loop("lab")
	_ambience_streams["containment"] = _make_ambient_loop("containment")
	_ambience_streams["power_plant"] = _make_ambient_loop("power_plant")
	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = -42.0
	add_child(_music_player)
	_music_crossfade_player = AudioStreamPlayer.new()
	_music_crossfade_player.volume_db = -42.0
	add_child(_music_crossfade_player)
	_music_layer_player = AudioStreamPlayer.new()
	_music_layer_player.volume_db = -48.0
	add_child(_music_layer_player)
	for theme_key in MUSIC_SPECS.keys():
		var theme_name := str(theme_key)
		_music_streams[theme_name] = _make_music_theme(theme_name)
		_music_layer_streams[theme_name] = _make_music_intensity_layer(theme_name)


func _process(delta: float) -> void:
	if _music_intensity_timer > 0.0:
		_music_intensity_timer = maxf(0.0, _music_intensity_timer - delta)
		if _music_intensity_timer <= 0.0:
			_music_intensity = _music_phase_intensity
			_set_music_layer_gain(_music_intensity)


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
		_music_intensity = 0.0
		_music_phase_intensity = 0.0
		_music_intensity_timer = 0.0
		if is_instance_valid(_music_fade) and _music_fade.is_running():
			_music_fade.kill()
		if is_instance_valid(_music_layer_fade) and _music_layer_fade.is_running():
			_music_layer_fade.kill()
		if is_instance_valid(_music_player):
			_music_player.stop()
		if is_instance_valid(_music_crossfade_player):
			_music_crossfade_player.stop()
		if is_instance_valid(_music_layer_player):
			_music_layer_player.stop()
		return
	if not _music_streams.has(theme_name) or not is_instance_valid(_music_player):
		return
	if _current_music == theme_name and (_music_player.playing or _music_crossfade_player.playing):
		return
	# Phase intensity belongs to one boss encounter. A new musical scene starts
	# cleanly instead of carrying Fisk's final-phase percussion into the city.
	if _current_music != theme_name:
		_music_intensity = 0.0
		_music_phase_intensity = 0.0
		_music_intensity_timer = 0.0
		_set_music_layer_gain(0.0)

	_current_music = theme_name
	if is_instance_valid(_music_fade) and _music_fade.is_running():
		_music_fade.kill()

	var outgoing := _music_player
	var incoming := _music_crossfade_player
	incoming.stop()
	incoming.stream = _music_streams[theme_name]
	incoming.volume_db = -42.0
	incoming.play()
	var spec: Dictionary = MUSIC_SPECS[theme_name]
	var target_volume := float(spec.get("volume_db", -20.0))
	_music_fade = create_tween()
	_music_fade.set_parallel(true)
	_music_fade.tween_property(incoming, "volume_db", target_volume, 1.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_music_fade.tween_property(outgoing, "volume_db", -42.0, 1.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_music_fade.chain().tween_callback(Callable(self, "_finish_music_crossfade").bind(outgoing, incoming))

	if _music_intensity_timer > 0.0:
		_music_layer_player.stop()
		_music_layer_player.stream = _music_layer_streams[theme_name]
		_music_layer_player.volume_db = -42.0
		_music_layer_target_db = -48.0
		_music_layer_player.play()
		_set_music_layer_gain(_music_intensity)


func _finish_music_crossfade(outgoing: AudioStreamPlayer, incoming: AudioStreamPlayer) -> void:
	if is_instance_valid(outgoing):
		outgoing.stop()
	_music_player = incoming
	_music_crossfade_player = outgoing


func boost_music(intensity: float = 1.0, duration: float = 2.8) -> void:
	if _current_music.is_empty() or not _music_layer_streams.has(_current_music):
		return
	_music_intensity = maxf(_music_phase_intensity, clampf(intensity, 0.0, 1.0))
	_music_intensity_timer = maxf(_music_intensity_timer, maxf(0.25, duration))
	_set_music_layer_gain(_music_intensity)


func set_music_phase_intensity(intensity: float) -> void:
	if _current_music.is_empty() or not _music_layer_streams.has(_current_music):
		return
	_music_phase_intensity = clampf(intensity, 0.0, 1.0)
	if _music_intensity_timer <= 0.0:
		_music_intensity = _music_phase_intensity
	else:
		_music_intensity = maxf(_music_intensity, _music_phase_intensity)
	_set_music_layer_gain(_music_intensity)


func get_music_phase_intensity() -> float:
	return _music_phase_intensity


func _set_music_layer_gain(intensity: float) -> void:
	if not is_instance_valid(_music_layer_player):
		return
	if intensity > 0.02 and _music_layer_streams.has(_current_music):
		var expected_stream: AudioStream = _music_layer_streams[_current_music]
		if _music_layer_player.stream != expected_stream or not _music_layer_player.playing:
			_music_layer_player.stop()
			_music_layer_player.stream = expected_stream
			var sync_position := 0.0
			var active_theme_stream: AudioStream = _music_streams.get(_current_music)
			if is_instance_valid(_music_player) and _music_player.playing and _music_player.stream == active_theme_stream:
				sync_position = _music_player.get_playback_position()
			elif is_instance_valid(_music_crossfade_player) and _music_crossfade_player.playing and _music_crossfade_player.stream == active_theme_stream:
				sync_position = _music_crossfade_player.get_playback_position()
			_music_layer_player.play(sync_position)
	var target_db := -48.0 if intensity <= 0.02 else lerpf(-36.0, -13.5, clampf(intensity, 0.0, 1.0))
	if absf(target_db - _music_layer_target_db) < 0.8 and (_music_layer_player.playing or intensity <= 0.02):
		return
	_music_layer_target_db = target_db
	if is_instance_valid(_music_layer_fade) and _music_layer_fade.is_running():
		_music_layer_fade.kill()
	_music_layer_fade = create_tween()
	_music_layer_fade.tween_property(_music_layer_player, "volume_db", target_db, 0.32 if intensity > 0.02 else 0.78).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if intensity <= 0.02:
		_music_layer_fade.tween_callback(Callable(self, "_stop_music_layer_if_silent"))


func _stop_music_layer_if_silent() -> void:
	if _music_intensity <= 0.02 and is_instance_valid(_music_layer_player):
		_music_layer_player.stop()


func get_music_theme_names() -> Array[String]:
	var names: Array[String] = []
	for theme_key in MUSIC_SPECS.keys():
		names.append(str(theme_key))
	names.sort()
	return names


func get_music_theme_signature(theme_name: String) -> String:
	if not MUSIC_SPECS.has(theme_name):
		return ""
	var spec: Dictionary = MUSIC_SPECS[theme_name]
	return "%s|%s|%s" % [str(spec.get("roots", [])), str(spec.get("thirds", [])), str(spec.get("motif", []))]


func get_music_theme_stream(theme_name: String) -> AudioStreamWAV:
	return _music_streams.get(theme_name) as AudioStreamWAV


func get_current_music_theme() -> String:
	return _current_music


func is_music_intensity_active() -> bool:
	return _music_intensity > 0.02


func _midi_to_hz(note: int) -> float:
	return 440.0 * pow(2.0, (float(note) - 69.0) / 12.0)


func _make_music_theme(theme_name: String) -> AudioStreamWAV:
	# Each theme has its own written motif, chord movement and tempo. The lead,
	# bass, sustained harmony and original drum pattern are synthesized separately.
	var spec: Dictionary = MUSIC_SPECS.get(theme_name, MUSIC_SPECS["heroic_city"])
	var tempo := float(spec["tempo"])
	var duration := 32.0 * 60.0 / tempo
	var count := int(float(MIX_RATE) * duration)
	var pcm := PackedByteArray()
	pcm.resize(count * 2)
	var roots: Array = spec["roots"]
	var thirds: Array = spec["thirds"]
	var motif: Array = spec["motif"]
	var drum_style := int(spec.get("drum_style", 0))
	var beat_duration := 60.0 / tempo

	for i in range(count):
		var t := float(i) / float(MIX_RATE)
		var beat_position := t / beat_duration
		var beat_index := int(floor(beat_position))
		var beat_phase := fposmod(beat_position, 1.0)
		var bar_index := int(floor(float(beat_index) / 4.0)) % 4
		var root_midi := int(roots[bar_index])
		var root_hz := _midi_to_hz(root_midi)
		var third_hz := _midi_to_hz(root_midi + int(thirds[bar_index]))
		var fifth_hz := _midi_to_hz(root_midi + 7)
		var octave_hz := _midi_to_hz(root_midi + 12)

		var bass_phase := TAU * _midi_to_hz(root_midi - 12) * t
		var bass := sin(bass_phase) * 0.18 + sin(bass_phase * 2.0) * 0.045
		var pad := sin(TAU * root_hz * t) * 0.052
		pad += sin(TAU * third_hz * t) * 0.048
		pad += sin(TAU * fifth_hz * t) * 0.038
		pad += sin(TAU * octave_hz * t) * 0.022

		var motif_interval := int(motif[beat_index % motif.size()])
		var lead := 0.0
		if motif_interval >= 0:
			var note_hz := _midi_to_hz(root_midi + 12 + motif_interval)
			var lead_phase := TAU * note_hz * t
			var lead_env := exp(-beat_phase * (3.0 if drum_style in [0, 1] else 4.2))
			var bright_lead := sin(lead_phase) * 0.62 + sin(lead_phase * 2.0) * 0.24 + sin(lead_phase * 3.0) * 0.08
			lead = bright_lead * lead_env * (0.13 if drum_style in [0, 1, 2] else 0.095)
			lead += sin(lead_phase * 1.003) * lead_env * 0.022

		var beat_in_bar := beat_index % 4
		var kick := 0.0
		if beat_in_bar == 0 or beat_in_bar == 2 or (drum_style == 7 and beat_in_bar == 3):
			var kick_env := exp(-beat_phase * (19.0 if drum_style == 7 else 17.0))
			kick = sin(TAU * (60.0 - 27.0 * beat_phase) * beat_phase) * kick_env * (0.19 if drum_style == 5 else (0.31 if drum_style == 7 else 0.26))
		var snare := 0.0
		if beat_in_bar == 1 or beat_in_bar == 3:
			var snare_env := exp(-beat_phase * 22.0)
			snare = (sin(TAU * 183.0 * beat_phase) + sin(TAU * 271.0 * beat_phase) * 0.42 + sin(TAU * 397.0 * beat_phase) * 0.18) * snare_env * (0.074 if drum_style == 7 else 0.052)
		var hat_phase := fposmod(beat_position * 2.0, 1.0)
		var hat := sin(TAU * ((2450.0 if drum_style == 7 else 1850.0) + 90.0 * sin(t * 2.0)) * t) * exp(-hat_phase * 36.0) * (0.024 if drum_style == 7 else 0.018)
		var accent := sin(TAU * _midi_to_hz(root_midi + 24) * t) * (0.012 if drum_style in [0, 1] else 0.021)
		var brass_stab := 0.0
		if drum_style == 7 and (beat_in_bar == 0 or beat_in_bar == 3):
			var stab_envelope := exp(-beat_phase * 5.8)
			var brass_root := TAU * _midi_to_hz(root_midi + 12) * t
			var brass_third := TAU * _midi_to_hz(root_midi + int(thirds[bar_index]) + 12) * t
			var brass_fifth := TAU * _midi_to_hz(root_midi + 19) * t
			var brass_wave := sin(brass_root) + sin(brass_root * 2.0) * 0.36 + sin(brass_third) * 0.72 + sin(brass_third * 2.0) * 0.22 + sin(brass_fifth) * 0.46
			brass_stab = tanh(brass_wave * 1.45) * stab_envelope * 0.074
		var raw := bass + pad + lead + kick + snare + hat + accent + brass_stab
		if drum_style == 3:
			raw += sin(TAU * _midi_to_hz(root_midi + 19) * t) * (0.018 + 0.009 * sin(t * 9.0))
		elif drum_style in [4, 6]:
			raw += sin(TAU * _midi_to_hz(root_midi - 5) * t) * 0.036
		elif drum_style == 7:
			# Original industrial villain texture: gated low-mid ostinato and
			# clipped, slightly saturated upper harmonics; no sampled source.
			var riff_phase := fposmod(beat_position * 2.0, 1.0)
			var riff_envelope := exp(-riff_phase * 4.6)
			var riff_hz := _midi_to_hz(root_midi + 19)
			var riff := sin(TAU * riff_hz * t) + sin(TAU * riff_hz * 2.01 * t) * 0.42
			raw += tanh(riff * 2.1) * riff_envelope * 0.055
			raw += sin(TAU * _midi_to_hz(root_midi - 24) * t) * (0.045 + 0.018 * sin(t * 1.7))
		elif drum_style == 5:
			raw *= 0.74

		var seam := clampf(minf(t / 0.09, (duration - t) / 0.09), 0.0, 1.0)
		var sample := int(clampf(raw * seam * 24500.0, -32768.0, 32767.0)) & 0xFFFF
		pcm[i * 2] = sample & 0xFF
		pcm[i * 2 + 1] = (sample >> 8) & 0xFF

	var wav := _build_wav(pcm)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = count
	return wav


func _make_music_intensity_layer(theme_name: String) -> AudioStreamWAV:
	# A rhythm-only companion loop; it starts at the active theme's playback
	# position so a combo lifts the arrangement without restarting the song.
	var spec: Dictionary = MUSIC_SPECS.get(theme_name, MUSIC_SPECS["heroic_city"])
	var tempo := float(spec["tempo"])
	var duration := 32.0 * 60.0 / tempo
	var count := int(float(MIX_RATE) * duration)
	var style := int(spec.get("drum_style", 0))
	var beat_duration := 60.0 / tempo
	var pcm := PackedByteArray()
	pcm.resize(count * 2)

	for i in range(count):
		var t := float(i) / float(MIX_RATE)
		var beat_position := t / beat_duration
		var beat_index := int(floor(beat_position))
		var beat_phase := fposmod(beat_position, 1.0)
		var beat_in_bar := beat_index % 4
		var kick := 0.0
		if beat_in_bar == 0 or beat_in_bar == 2:
			kick = sin(TAU * (68.0 - 30.0 * beat_phase) * beat_phase) * exp(-beat_phase * 20.0) * (0.50 if style == 7 else 0.40)
		var snare := 0.0
		if beat_in_bar == 1 or beat_in_bar == 3:
			var env := exp(-beat_phase * 25.0)
			snare = (sin(TAU * 190.0 * beat_phase) + sin(TAU * 286.0 * beat_phase) * 0.5 + sin(TAU * 412.0 * beat_phase) * 0.24) * env * (0.23 if style == 7 else 0.18)
		var hat_phase := fposmod(beat_position * 2.0, 1.0)
		var hat := sin(TAU * (2050.0 + float(style * 37) + 115.0 * sin(t * 2.5)) * t) * exp(-hat_phase * 42.0) * 0.08
		var tom := 0.0
		if style in [2, 4, 6, 7] and beat_in_bar == 3:
			tom = sin(TAU * (112.0 - 28.0 * beat_phase) * beat_phase) * exp(-beat_phase * 10.0) * (0.15 if style == 7 else 0.10)
		var raw := kick + snare + hat + tom
		var seam := clampf(minf(t / 0.09, (duration - t) / 0.09), 0.0, 1.0)
		var sample := int(clampf(raw * seam * 14500.0, -32768.0, 32767.0)) & 0xFFFF
		pcm[i * 2] = sample & 0xFF
		pcm[i * 2 + 1] = (sample >> 8) & 0xFF

	var wav := _build_wav(pcm)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = count
	return wav


func _make_police_siren(dur: float) -> AudioStreamWAV:
	var count := int(float(MIX_RATE) * dur)
	var pcm := PackedByteArray()
	pcm.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(max(1, count - 1))
		var siren_cycle := 0.5 + 0.5 * sin(TAU * 2.15 * t)
		var frequency := lerpf(610.0, 1040.0, siren_cycle)
		phase = fposmod(phase + TAU * frequency / float(MIX_RATE), TAU)
		var tone := sin(phase) * 0.78 + sin(phase * 2.01) * 0.16
		var envelope := minf(1.0, t * 9.0) * (1.0 - 0.18 * t)
		var sample := int(clampf(tone * envelope * 20500.0, -32768.0, 32767.0)) & 0xFFFF
		pcm[i * 2] = sample & 0xFF
		pcm[i * 2 + 1] = (sample >> 8) & 0xFF
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = pcm
	return stream


func _make_thunder() -> AudioStreamWAV:
	# Original low-frequency storm roll: a sharp distant crack followed by
	# overlapping, slowly decaying rumbles. Generated once as a compact WAV.
	const DURATION := 2.45
	var count := int(float(MIX_RATE) * DURATION)
	var pcm := PackedByteArray()
	pcm.resize(count * 2)
	for i in range(count):
		var t := float(i) / float(MIX_RATE)
		var noise := randf_range(-1.0, 1.0)
		var crack_envelope := exp(-t * 19.0)
		var roll_envelope := exp(-maxf(0.0, t - 0.08) * 1.28)
		var far_roll_envelope := exp(-maxf(0.0, t - 0.38) * 1.55)
		var low := sin(TAU * (42.0 * t + 1.5 * sin(t * 2.8))) * 0.34
		low += sin(TAU * (63.0 * t + 0.9 * sin(t * 2.1 + 0.4))) * 0.24
		low += sin(TAU * (29.0 * t + 1.8 * sin(t * 1.7))) * 0.20
		var mid := sin(TAU * (112.0 - 18.0 * minf(t, 1.0)) * t) * 0.12
		var raw := noise * (0.48 * crack_envelope + 0.10 * roll_envelope)
		raw += low * roll_envelope + mid * far_roll_envelope
		raw += noise * 0.065 * far_roll_envelope
		raw *= minf(1.0, t * 65.0)
		var sample := int(clampf(tanh(raw * 1.35) * 24500.0, -32768.0, 32767.0)) & 0xFFFF
		pcm[i * 2] = sample & 0xFF
		pcm[i * 2 + 1] = (sample >> 8) & 0xFF
	return _build_wav(pcm)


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
