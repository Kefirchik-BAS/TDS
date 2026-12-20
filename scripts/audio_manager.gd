extends Node
## Browser-safe procedural sound effects. Uses non-positional players on Master.

const SAMPLE_RATE := 22050
var _streams: Dictionary = {}
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	add_to_group("audio_manager")
	_rng.randomize()
	for sound_name in ["gunshot", "impact", "footstep", "reload", "alert", "hit"]:
		_streams[sound_name] = _build_stream(sound_name)

func play(sound_name: String, _at: Vector2 = Vector2.ZERO, volume_db: float = 0.0) -> void:
	if not _streams.has(sound_name):
		push_warning("AudioManager: unknown sound: " + sound_name)
		return
	var player := AudioStreamPlayer.new()
	player.stream = _streams[sound_name]
	player.bus = "Master"
	player.volume_db = volume_db
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func _build_stream(kind: String) -> AudioStreamWAV:
	var duration := 0.18
	match kind:
		"gunshot": duration = 0.24
		"impact": duration = 0.14
		"footstep": duration = 0.12
		"reload": duration = 0.28
		"alert": duration = 0.34
		"hit": duration = 0.18
	var count := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var noise := _rng.randf_range(-1.0, 1.0)
		var envelope := 0.0
		var sample := 0.0
		match kind:
			"gunshot":
				envelope = exp(-t * 13.0)
				phase += TAU * (105.0 - 42.0 * t) / SAMPLE_RATE
				sample = (noise * 0.72 + sin(phase) * 0.28) * envelope
			"impact":
				envelope = exp(-t * 32.0)
				phase += TAU * (980.0 - 300.0 * t) / SAMPLE_RATE
				sample = (noise * 0.48 + sin(phase) * 0.52) * envelope
			"footstep":
				envelope = exp(-t * 27.0)
				phase += TAU * 82.0 / SAMPLE_RATE
				sample = (noise * 0.62 + sin(phase) * 0.38) * envelope
			"reload":
				envelope = exp(-t * 12.0)
				phase += TAU * (430.0 if t < 0.12 else 760.0) / SAMPLE_RATE
				sample = (noise * 0.24 + sin(phase) * 0.76) * envelope
			"alert":
				envelope = minf(1.0, t * 32.0) * exp(-t * 3.2)
				phase += TAU * (560.0 if t < 0.16 else 760.0) / SAMPLE_RATE
				sample = sin(phase) * envelope
			"hit":
				envelope = exp(-t * 21.0)
				phase += TAU * 165.0 / SAMPLE_RATE
				sample = (noise * 0.6 + sin(phase) * 0.4) * envelope
		var pcm := int(clampi(int(sample * 30000.0), -32768, 32767))
		bytes.encode_s16(i * 2, pcm)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	return stream
