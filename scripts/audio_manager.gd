extends Node
## Runtime-generated sound effects. No external audio files or downloads required.

const SAMPLE_RATE := 22050
var _streams: Dictionary = {}
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	add_to_group("audio_manager")
	_rng.randomize()
	for sound_name in ["gunshot", "impact", "footstep", "reload", "alert", "hit"]:
		_streams[sound_name] = _build_stream(sound_name)

func play(sound_name: String, at: Vector2 = Vector2.ZERO, volume_db: float = 0.0) -> void:
	if not _streams.has(sound_name):
		return
	var player := AudioStreamPlayer2D.new()
	player.stream = _streams[sound_name]
	player.global_position = at
	player.volume_db = volume_db
	player.max_distance = 1900.0
	player.attenuation = 1.0
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func _build_stream(kind: String) -> AudioStreamWAV:
	var duration := 0.18
	match kind:
		"gunshot": duration = 0.22
		"impact": duration = 0.12
		"footstep": duration = 0.10
		"reload": duration = 0.16
		"alert": duration = 0.30
		"hit": duration = 0.16
	var count := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var phase := 0.0
	var previous_noise := 0.0
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var envelope := 0.0
		var sample := 0.0
		var noise := _rng.randf_range(-1.0, 1.0)
		match kind:
			"gunshot":
				envelope = exp(-t * 19.0)
				phase += TAU * (78.0 - 24.0 * t) / SAMPLE_RATE
				sample = (noise * 0.62 + sin(phase) * 0.38) * envelope
			"impact":
				envelope = exp(-t * 48.0)
				phase += TAU * 720.0 / SAMPLE_RATE
				sample = (noise * 0.72 + sin(phase) * 0.28) * envelope
			"footstep":
				envelope = exp(-t * 34.0)
				phase += TAU * 105.0 / SAMPLE_RATE
				sample = (noise * 0.42 + sin(phase) * 0.28 + previous_noise * 0.30) * envelope
			"reload":
				envelope = exp(-t * 22.0)
				phase += TAU * (360.0 + 420.0 * t) / SAMPLE_RATE
				sample = (noise * 0.35 + sin(phase) * 0.65) * envelope
			"alert":
				envelope = minf(1.0, t * 35.0) * exp(-t * 3.8)
				phase += TAU * (620.0 if t < 0.14 else 830.0) / SAMPLE_RATE
				sample = sin(phase) * envelope * 0.7
			"hit":
				envelope = exp(-t * 27.0)
				phase += TAU * 145.0 / SAMPLE_RATE
				sample = (noise * 0.55 + sin(phase) * 0.45) * envelope
		previous_noise = noise
		var pcm := int(clampi(int(sample * 26000.0), -32768, 32767))
		bytes.encode_s16(i * 2, pcm)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	return stream
