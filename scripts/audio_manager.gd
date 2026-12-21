extends Node
## Loads CC0 combat audio assets with procedural fallbacks for missing actions.
const SAMPLE_RATE := 22050
const WEAPON_SOUNDS := [
	"res://assets/audio/weapons/rifle_556.mp3",
	"res://assets/audio/weapons/pistol_9mm.mp3",
	"res://assets/audio/weapons/shotgun_12ga.mp3",
	"res://assets/audio/weapons/smg_9mm.mp3",
	"res://assets/audio/weapons/suppressed.mp3"
]
const FOOTSTEP_SOUNDS := [
	"res://assets/audio/foley/footstep_grass.ogg",
	"res://assets/audio/foley/footstep_concrete.ogg"
]
var _streams: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _ambience_player: AudioStreamPlayer
var _weapon_streams: Array[AudioStream] = []
var _footstep_streams: Array[AudioStream] = []
var _combat_ambience_active := false

func _ready() -> void:
	add_to_group("audio_manager")
	_rng.randomize()
	for sound_name in ["gunshot", "impact", "footstep", "reload", "alert", "hit"]:
		_streams[sound_name] = _build_stream(sound_name)
	for path in WEAPON_SOUNDS:
		var stream := load(path) as AudioStream
		if stream != null:
			_weapon_streams.append(stream)
	for path in FOOTSTEP_SOUNDS:
		var stream := load(path) as AudioStream
		if stream != null:
			_footstep_streams.append(stream)
	if not _weapon_streams.is_empty():
		_streams["gunshot"] = _weapon_streams[0]
	if not _footstep_streams.is_empty():
		_streams["footstep"] = _footstep_streams[0]
	_start_ambience()

func _start_ambience() -> void:
	var stream := load("res://assets/audio/ambience/bed_quiet.mp3") as AudioStreamMP3
	if stream == null:
		return
	stream.loop = true
	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.name = "AmbientBed"
	_ambience_player.stream = stream
	_ambience_player.volume_db = -22.0
	add_child(_ambience_player)
	_ambience_player.play()

func set_combat_ambience(active: bool) -> void:
	if _ambience_player == null or active == _combat_ambience_active:
		return
	_combat_ambience_active = active
	if active:
		var combat := load("res://assets/audio/ambience/bed_contact.mp3") as AudioStreamMP3
		if combat != null:
			combat.loop = true
			_ambience_player.stream = combat
	else:
		var quiet := load("res://assets/audio/ambience/bed_quiet.mp3") as AudioStreamMP3
		if quiet != null:
			quiet.loop = true
		_ambience_player.stream = quiet
	_ambience_player.play()

func play(sound_name: String, at: Vector2 = Vector2.ZERO, volume_db: float = 0.0) -> void:
	if not _streams.has(sound_name):
		push_warning("AudioManager: unknown sound: " + sound_name)
		return
	var stream: AudioStream = _streams[sound_name]
	if sound_name == "gunshot" and not _weapon_streams.is_empty():
		stream = _weapon_streams[0]
	elif sound_name == "footstep" and not _footstep_streams.is_empty():
		stream = _footstep_streams[_rng.randi_range(0, _footstep_streams.size() - 1)]
	var player := AudioStreamPlayer2D.new()
	player.stream = stream
	player.bus = "Master"
	player.volume_db = volume_db
	player.global_position = at
	player.max_distance = 1200.0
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
