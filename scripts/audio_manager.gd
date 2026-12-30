extends Node

const RATE := 11025
var music_player: AudioStreamPlayer
var effect_player: AudioStreamPlayer
var streams: Dictionary = {}

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -18.0
	add_child(music_player)
	effect_player = AudioStreamPlayer.new()
	effect_player.volume_db = -7.0
	add_child(effect_player)
	streams["music"] = _make_melody()
	streams["jump"] = _make_tone(660.0, 0.09, 0.12)
	streams["collect"] = _make_tone(880.0, 0.17, 0.17)
	streams["checkpoint"] = _make_tone(523.25, 0.30, 0.14)
	music_player.stream = streams["music"]
	music_player.play()

func play_effect(name: String) -> void:
	if streams.has(name):
		effect_player.stream = streams[name]
		effect_player.play()

func _make_tone(frequency: float, length: float, amplitude: float) -> AudioStreamWAV:
	var sample_count := int(RATE * length)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i in sample_count:
		var phase := TAU * frequency * float(i) / RATE
		var envelope := 1.0 - float(i) / sample_count
		var sample := int(sin(phase) * amplitude * envelope * 32767.0)
		data.encode_s16(i * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	return stream

func _make_melody() -> AudioStreamWAV:
	var notes := [392.0, 523.25, 587.33, 523.25, 440.0, 392.0, 329.63, 392.0,
		440.0, 523.25, 659.25, 587.33, 523.25, 440.0, 392.0, 329.63]
	var beat := 0.22
	var samples_per_note := int(RATE * beat)
	var data := PackedByteArray()
	data.resize(samples_per_note * notes.size() * 2)
	for n in notes.size():
		for i in samples_per_note:
			var phase: float = TAU * notes[n] * float(i) / RATE
			var envelope := 1.0 - float(i) / samples_per_note
			var sample := int(sin(phase) * 0.09 * envelope * 32767.0)
			data.encode_s16((n * samples_per_note + i) * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = samples_per_note * notes.size()
	stream.data = data
	return stream
