extends Node2D
class_name CharacterVisual
## Layered 32-direction character renderer.
##
## Directional atlas layout:
##   one animation per texture; 32 columns are animation frames and 32 rows
##   are directions. Layout example:
##   {"idle": {"row_start": 0, "frames": 32, "fps": 24, "loop": true}}
##
## Legacy layouts such as "idle_south": {"row": 0, "frames": 8} remain supported.

const DIRECTION_COUNT := 32
const DIRECTION_SUFFIX := "_d"
const LEGACY_DIRECTIONS := [
	"east", "south_east", "south", "south_west",
	"west", "north_west", "north", "north_east"
]

static var _texture_cache: Dictionary = {}

var layers: Dictionary = {}
var current_state := "idle"
var current_facing := "south"
var current_direction := 8
var _hit_lock := 0.0
var _one_shot_lock := 0.0

func _process(delta: float) -> void:
	if _hit_lock > 0.0:
		_hit_lock = maxf(0.0, _hit_lock - delta)
		if _hit_lock == 0.0:
			play_state("idle")
	elif _one_shot_lock > 0.0:
		_one_shot_lock = maxf(0.0, _one_shot_lock - delta)
		if _one_shot_lock == 0.0 and current_state in ["shoot", "reload", "hit"]:
			play_state("idle")

## Adds/replaces a synchronized visual layer.
## Directional layout entries use row_start + direction_index, with frames
## laid out left-to-right. A directions array may override individual rows.
func set_layer_texture(
	layer_name: String,
	texture_path: String,
	frame_size: Vector2i,
	layout: Dictionary,
	layer_z: int = 0,
	layer_offset: Vector2 = Vector2.ZERO
) -> bool:
	if frame_size.x <= 0 or frame_size.y <= 0:
		push_warning("CharacterVisual: frame size must be positive.")
		return false

	var texture := _load_cached_texture(texture_path)
	if texture == null:
		push_warning("CharacterVisual: texture not found: " + texture_path)
		return false

	var sprite_frames := SpriteFrames.new()
	sprite_frames.remove_animation("default")
	var texture_size := Vector2i(texture.get_width(), texture.get_height())

	for animation_name in layout:
		var definition: Dictionary = layout[animation_name]
		var frame_count := maxi(1, int(definition.get("frames", 32)))
		var fps := maxf(1.0, float(definition.get("fps", 24.0)))
		var loops := bool(definition.get("loop", true))

		if definition.has("row_start") or definition.has("directions"):
			var direction_rows: Array = definition.get("directions", [])
			var row_start := int(definition.get("row_start", 0))
			var direction_count := mini(DIRECTION_COUNT, int(definition.get("direction_count", DIRECTION_COUNT)))
			for direction_index in range(direction_count):
				var row := int(direction_rows[direction_index]) if direction_index < direction_rows.size() else row_start + direction_index
				var animation_id := _directional_animation_name(str(animation_name), direction_index)
				if not _append_atlas_animation(sprite_frames, texture, texture_size, animation_id, row, frame_count, frame_size, fps, loops):
					return false
		else:
			# Backward-compatible single-row animation definition.
			var row := int(definition.get("row", 0))
			if not _append_atlas_animation(sprite_frames, texture, texture_size, str(animation_name), row, frame_count, frame_size, fps, loops):
				return false

	var sprite: AnimatedSprite2D
	if layers.has(layer_name):
		sprite = layers[layer_name]["sprite"] as AnimatedSprite2D
	else:
		sprite = AnimatedSprite2D.new()
		sprite.name = layer_name
		add_child(sprite)

	layers[layer_name] = {"sprite": sprite, "frames": sprite_frames}
	sprite.sprite_frames = sprite_frames
	sprite.position = layer_offset
	sprite.z_index = layer_z
	sprite.centered = true
	_apply_animation(sprite, true)
	return true

## Adds one animation atlas to an existing layer without replacing its other states.
## Each atlas is 32 frames wide by 32 direction rows high.
func add_animation_atlas(
	layer_name: String,
	animation_name: String,
	texture_path: String,
	frame_size: Vector2i,
	fps: float = 24.0,
	loops: bool = true,
	layer_z: int = 0,
	layer_offset: Vector2 = Vector2.ZERO
) -> bool:
	if frame_size.x <= 0 or frame_size.y <= 0:
		push_warning("CharacterVisual: frame size must be positive.")
		return false
	var texture := _load_cached_texture(texture_path)
	if texture == null:
		push_warning("CharacterVisual: texture not found: " + texture_path)
		return false

	var sprite: AnimatedSprite2D
	var sprite_frames: SpriteFrames
	if layers.has(layer_name):
		sprite = layers[layer_name]["sprite"] as AnimatedSprite2D
		sprite_frames = sprite.sprite_frames
	else:
		sprite = AnimatedSprite2D.new()
		sprite.name = layer_name
		sprite_frames = SpriteFrames.new()
		sprite_frames.remove_animation("default")
		sprite.sprite_frames = sprite_frames
		add_child(sprite)
		layers[layer_name] = {"sprite": sprite, "frames": sprite_frames}

	for direction_index in range(DIRECTION_COUNT):
		var animation_id := _directional_animation_name(animation_name, direction_index)
		if sprite_frames.has_animation(animation_id):
			sprite_frames.remove_animation(animation_id)
		if not _append_atlas_animation(
			sprite_frames, texture, Vector2i(texture.get_width(), texture.get_height()), animation_id,
			direction_index, 32, frame_size, fps, loops
		):
			return false

	sprite.position = layer_offset
	sprite.z_index = layer_z
	sprite.centered = true
	_apply_animation(sprite, true)
	return true

func _append_atlas_animation(
	sprite_frames: SpriteFrames,
	texture: Texture2D,
	texture_size: Vector2i,
	animation_id: String,
	row: int,
	frame_count: int,
	frame_size: Vector2i,
	fps: float,
	loops: bool
) -> bool:
	if row < 0 or (row + 1) * frame_size.y > int(texture_size.y):
		push_warning("CharacterVisual: row outside texture for animation " + animation_id)
		return false
	if frame_count * frame_size.x > int(texture_size.x):
		push_warning("CharacterVisual: frame columns outside texture for animation " + animation_id)
		return false

	sprite_frames.add_animation(animation_id)
	sprite_frames.set_animation_speed(animation_id, fps)
	sprite_frames.set_animation_loop(animation_id, loops)
	for frame_index in range(frame_count):
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(
			frame_index * frame_size.x,
			row * frame_size.y,
			frame_size.x,
			frame_size.y
		)
		sprite_frames.add_frame(animation_id, atlas)
	return true

func _load_cached_texture(texture_path: String) -> Texture2D:
	if _texture_cache.has(texture_path):
		return _texture_cache[texture_path] as Texture2D
	var texture := load(texture_path) as Texture2D
	if texture != null:
		_texture_cache[texture_path] = texture
	return texture

func equip_layer(
	layer_name: String,
	texture_path: String,
	frame_size: Vector2i,
	layout: Dictionary,
	layer_z: int,
	layer_offset: Vector2 = Vector2.ZERO
) -> bool:
	if texture_path.is_empty():
		remove_layer(layer_name)
		return true
	return set_layer_texture(layer_name, texture_path, frame_size, layout, layer_z, layer_offset)

func remove_layer(layer_name: String) -> void:
	if not layers.has(layer_name):
		return
	(layers[layer_name]["sprite"] as AnimatedSprite2D).queue_free()
	layers.erase(layer_name)

func set_layer_visible(layer_name: String, is_visible: bool) -> void:
	if layers.has(layer_name):
		(layers[layer_name]["sprite"] as AnimatedSprite2D).visible = is_visible

func play_state(state_name: String, force_restart: bool = false) -> void:
	current_state = state_name
	for layer_name in layers:
		_apply_animation(layers[layer_name]["sprite"] as AnimatedSprite2D, force_restart)

func set_facing_from_vector(direction: Vector2) -> void:
	if direction.length_squared() < 0.001:
		return
	# In screen coordinates (+Y down), positive angles advance clockwise.
	# D00 = east; direction indices increase clockwise in 11.25-degree steps.
	var angle := fposmod(direction.angle(), TAU)
	current_direction = int(round(angle / TAU * DIRECTION_COUNT)) % DIRECTION_COUNT
	current_facing = LEGACY_DIRECTIONS[int(round(float(current_direction) / 4.0)) % 8]
	for layer_name in layers:
		_apply_animation(layers[layer_name]["sprite"] as AnimatedSprite2D)

## True while a hit reaction or other one-shot animation owns the character pose.
func is_action_locked() -> bool:
	return _hit_lock > 0.0 or _one_shot_lock > 0.0

func play_one_shot(state_name: String, lock_seconds: float = 0.18) -> void:
	_one_shot_lock = maxf(0.05, lock_seconds)
	play_state(state_name, true)

func play_hit(lock_seconds: float = 0.32) -> void:
	_hit_lock = maxf(0.05, lock_seconds)
	_one_shot_lock = 0.0
	play_state("hit", true)

func _directional_animation_name(state_name: String, direction_index: int) -> String:
	return state_name + DIRECTION_SUFFIX + ("%02d" % direction_index)

func _apply_animation(sprite: AnimatedSprite2D, force_restart: bool = false) -> void:
	if sprite.sprite_frames == null:
		return
	var directional := _directional_animation_name(current_state, current_direction)
	var legacy := current_state + "_" + current_facing
	var chosen := ""
	if sprite.sprite_frames.has_animation(directional):
		chosen = directional
	elif sprite.sprite_frames.has_animation(legacy):
		chosen = legacy
	elif sprite.sprite_frames.has_animation(current_state):
		chosen = current_state
	else:
		return

	if force_restart or sprite.animation != chosen:
		var progress := sprite.frame_progress
		sprite.play(chosen)
		if not force_restart:
			sprite.frame_progress = progress


## Returns whether a named visual layer is currently installed.
func has_layer(layer_name: String) -> bool:
	return layers.has(layer_name)

## Changes draw order without rebuilding the atlas.
func set_layer_z_index(layer_name: String, value: int) -> void:
	if layers.has(layer_name):
		(layers[layer_name]["sprite"] as AnimatedSprite2D).z_index = value
