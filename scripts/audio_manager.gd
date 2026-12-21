extends Node
## Plays positional, licensed audio recordings. No procedural waveform synthesis is used.
const WEAPON_SOUNDS := [
	"res://assets/audio/weapons/rifle_556.mp3",
	"res://assets/audio/weapons/pistol_9mm.mp3",
	"res://assets/audio/weapons/shotgun_12ga.mp3",
	"res://assets/audio/weapons/smg_9mm.mp3",
	"res://assets/audio/weapons/suppressed.mp3"
]
const SOUND_FILES := {
	"gunshot": ["res://assets/audio/weapons/rifle_556.mp3"],
	"impact": ["res://assets/audio/impacts/impact_generic.ogg"],
	"reload": [
		"res://assets/audio/foley/belt_handle_1.ogg",
		"res://assets/audio/foley/belt_handle_2.ogg",
		"res://assets/audio/foley/metal_latch.ogg",
		"res://assets/audio/foley/metal_click.ogg",
		"res://assets/audio/foley/cloth_1.ogg",
		"res://assets/audio/foley/cloth_2.ogg"
	],
	"alert": [
		"res://assets/audio/foley/metal_click.ogg",
		"res://assets/audio/foley/metal_latch.ogg"
	],
	"hit": [
		"res://assets/audio/foley/impact_body_heavy.ogg",
		"res://assets/audio/foley/impact_body_medium.ogg",
		"res://assets/audio/foley/impact_soft_heavy.ogg"
	],
	"melee": [
		"res://assets/audio/foley/knife_slice_1.ogg",
		"res://assets/audio/foley/knife_slice_2.ogg"
	],
	"enemy_shot": [
		"res://assets/audio/weapons/rifle_556.mp3",
		"res://assets/audio/weapons/smg_9mm.mp3"
	],
	"glass_break": [
		"res://assets/audio/foley/impact_glass_heavy.ogg",
		"res://assets/audio/foley/impact_glass_heavy_2.ogg"
	],
	"wood_break": [
		"res://assets/audio/foley/impact_wood_heavy.ogg",
		"res://assets/audio/foley/impact_wood_heavy_2.ogg",
		"res://assets/audio/foley/impact_wood_medium.ogg"
	],
	"metal_break": ["res://assets/audio/foley/impact_metal_heavy.ogg"],
	"footstep": [
		"res://assets/audio/foley/footstep_concrete.ogg",
		"res://assets/audio/foley/footstep_grass.ogg"
	],
	"footstep_concrete": [
		"res://assets/audio/foley/footstep_concrete.ogg",
		"res://assets/audio/foley/footstep_concrete_2.ogg",
		"res://assets/audio/foley/footstep_concrete_3.ogg"
	],
	"footstep_grass": [
		"res://assets/audio/foley/footstep_grass.ogg",
		"res://assets/audio/foley/footstep_grass_2.ogg",
		"res://assets/audio/foley/footstep_grass_3.ogg"
	],
	"footstep_wood": [
		"res://assets/audio/foley/footstep_wood.ogg",
		"res://assets/audio/foley/footstep_wood_2.ogg",
		"res://assets/audio/foley/footstep_rpg_1.ogg",
		"res://assets/audio/foley/footstep_rpg_2.ogg"
	],
	"footstep_metal": [
		"res://assets/audio/foley/footstep_rpg_1.ogg",
		"res://assets/audio/foley/footstep_rpg_2.ogg"
	],
	"footstep_gravel": [
		"res://assets/audio/foley/footstep_gravel.ogg",
		"res://assets/audio/foley/footstep_gravel_2.ogg"
	],
	"weapon_swap": [
		"res://assets/audio/foley/cloth_1.ogg",
		"res://assets/audio/foley/cloth_2.ogg",
		"res://assets/audio/foley/belt_handle_1.ogg",
		"res://assets/audio/foley/belt_handle_2.ogg",
		"res://assets/audio/foley/metal_click.ogg"
	],
	"knife_draw": [
		"res://assets/audio/foley/draw_knife_1.ogg",
		"res://assets/audio/foley/draw_knife_2.ogg"
	],
	"glass_hit": ["res://assets/audio/foley/impact_glass_light.ogg"],
	"wood_hit": [
		"res://assets/audio/foley/impact_wood_light.ogg",
		"res://assets/audio/foley/impact_wood_medium.ogg"
	],
	"metal_hit": [
		"res://assets/audio/foley/impact_metal_light.ogg",
		"res://assets/audio/foley/impact_metal_heavy.ogg"
	],
	"casing_impact": [
		"res://assets/audio/foley/impact_metal_light.ogg",
		"res://assets/audio/foley/metal_click.ogg"
	]
}
var _sound_variants: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _ambience_player: AudioStreamPlayer
var _weapon_streams: Array[AudioStream] = []
var _combat_ambience_active := false

func _ready() -> void:
	add_to_group("audio_manager")
	_rng.randomize()
	for sound_name in SOUND_FILES:
		var loaded: Array[AudioStream] = []
		for path in SOUND_FILES[sound_name]:
			var stream := load(path) as AudioStream
			if stream != null:
				loaded.append(stream)
			else:
				push_warning("AudioManager: missing audio file: " + path)
		if not loaded.is_empty():
			_sound_variants[sound_name] = loaded
	for path in WEAPON_SOUNDS:
		var stream := load(path) as AudioStream
		if stream != null:
			_weapon_streams.append(stream)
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
	var stream := _pick_stream(_sound_variants.get(sound_name, []))
	if stream == null:
		push_warning("AudioManager: no recorded sound configured for: " + sound_name)
		return
	_play_stream_at(stream, at, volume_db)

func play_weapon(weapon_id: String, at: Vector2, volume_db: float = 0.0) -> void:
	var index := 0
	match weapon_id:
		"pistol": index = 1
		"shotgun": index = 2
		"smg": index = 3
		"suppressed": index = 4
	var stream: AudioStream = _weapon_streams[index] if index < _weapon_streams.size() else _pick_stream(_sound_variants.get("gunshot", []))
	_play_stream_at(stream, at, volume_db)

func play_weapon_swap(weapon_id: String, at: Vector2, volume_db: float = -13.0) -> void:
	var key := "knife_draw" if weapon_id == "knife" else "weapon_swap"
	_play_stream_at(_pick_stream(_sound_variants.get(key, [])), at, volume_db)

func play_footstep(surface: String, at: Vector2, volume_db: float = -12.0, running: bool = false) -> void:
	var key := "footstep_concrete"
	match surface:
		"grass", "soil":
			key = "footstep_grass"
		"gravel":
			key = "footstep_gravel"
		"metal":
			key = "footstep_metal"
		"wood":
			key = "footstep_wood"
	if running:
		volume_db += 1.5
	_play_stream_at(_pick_stream(_sound_variants.get(key, [])), at, volume_db)
	if surface == "metal":
		_play_stream_at(_pick_stream(_sound_variants.get("metal_hit", [])), at, volume_db - 19.0)

func play_surface_impact(surface: String, at: Vector2, volume_db: float = -7.0) -> void:
	var key := "impact"
	match surface:
		"metal":
			key = "metal_hit"
		"glass":
			key = "glass_hit"
		"wood":
			key = "wood_hit"
	_play_stream_at(_pick_stream(_sound_variants.get(key, [])), at, volume_db)

## Plays a quiet metallic clink when an ejected casing strikes or settles.
func play_casing_impact(at: Vector2, volume_db: float = -25.0) -> void:
	_play_stream_at(_pick_stream(_sound_variants.get("casing_impact", [])), at, volume_db)

func _pick_stream(variants: Array) -> AudioStream:
	if variants.is_empty():
		return null
	return variants[_rng.randi_range(0, variants.size() - 1)] as AudioStream

func _play_stream_at(stream: AudioStream, at: Vector2, volume_db: float) -> void:
	if stream == null:
		return
	var player := AudioStreamPlayer2D.new()
	player.stream = stream
	player.bus = "Master"
	player.volume_db = volume_db
	player.global_position = at
	player.max_distance = 1500.0
	player.attenuation = 1.25
	player.panning_strength = 1.0
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
