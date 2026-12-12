extends Node

const MIX_RATE := 22050
const POOL_SIZE := 8

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next_idx: int = 0


func _ready() -> void:
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.volume_db = -9.0
		add_child(p)
		_players.append(p)

	_streams["punch"] = _make_sweep(210.0, 70.0, 0.11, 0.45)
	_streams["heavy"] = _make_sweep(150.0, 42.0, 0.22, 0.65)
	_streams["thwip"] = _make_sweep(980.0, 320.0, 0.10, 0.28)
	_streams["repulsor"] = _make_sweep(1350.0, 420.0, 0.16, 0.12)
	_streams["unibeam"] = _make_sweep(420.0, 180.0, 0.48, 0.35)
	_streams["boom"] = _make_sweep(120.0, 32.0, 0.34, 0.85)
	_streams["hurt"] = _make_sweep(260.0, 95.0, 0.18, 0.25)
	_streams["sense"] = _make_sweep(920.0, 1480.0, 0.14, 0.0)
	_streams["pizza"] = _make_chime([523.25, 659.25, 783.99], 0.24)


func play_sfx(sfx_name: String, pitch_jitter: float = 0.08) -> void:
	if not _streams.has(sfx_name) or _players.is_empty():
		return
	var p := _players[_next_idx]
	_next_idx = (_next_idx + 1) % _players.size()
	p.stream = _streams[sfx_name]
	p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	p.play()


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
		var sample := int(clampf(raw * env * 28000.0, -32768.0, 32767.0)) & 0xFFFF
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


func _build_wav(pcm: PackedByteArray) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = pcm
	return wav
