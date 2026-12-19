extends Node2D
class_name CharacterVisual
## Layered sprite compositor for a top-down character.

var layers: Dictionary = {}
var current_state := "idle"
var current_facing := "south"
var _hit_lock := 0.0
var _one_shot_lock := 0.0

func _process(delta: float) -> void:
	if _hit_lock > 0.0:
		_hit_lock = maxf(0.0, _hit_lock - delta)
		if _hit_lock == 0.0:
			play_state("idle")
	elif _one_shot_lock > 0.0:
		_one_shot_lock = maxf(0.0, _one_shot_lock - delta)
		if _one_shot_lock == 0.0 and current_state == "shoot":
			play_state("idle")

## layout: {"idle_south":{"row":0,"frames":8,"fps":8,"loop":true}}
func set_layer_texture(layer_name: String, texture_path: String, frame_size: Vector2i, layout: Dictionary, layer_z: int = 0, layer_offset: Vector2 = Vector2.ZERO) -> bool:
	var texture := load(texture_path) as Texture2D
	if texture == null:
		push_warning("CharacterVisual: texture not found: " + texture_path)
		return false
	if frame_size.x <= 0 or frame_size.y <= 0:
		push_warning("CharacterVisual: frame size must be positive.")
		return false
	var sprite_frames := SpriteFrames.new()
	sprite_frames.remove_animation("default")
	for animation_name in layout:
		var definition: Dictionary = layout[animation_name]
		var row := int(definition.get("row", 0))
		var frame_count := maxi(1, int(definition.get("frames", 1)))
		var fps := maxf(1.0, float(definition.get("fps", 10.0)))
		sprite_frames.add_animation(animation_name)
		sprite_frames.set_animation_speed(animation_name, fps)
		sprite_frames.set_animation_loop(animation_name, bool(definition.get("loop", true)))
		for frame_index in range(frame_count):
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2i(frame_index * frame_size.x, row * frame_size.y, frame_size.x, frame_size.y)
			sprite_frames.add_frame(animation_name, atlas)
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
	_apply_animation(sprite)
	return true

func equip_layer(layer_name: String, texture_path: String, frame_size: Vector2i, layout: Dictionary, layer_z: int, layer_offset: Vector2 = Vector2.ZERO) -> bool:
	if texture_path.is_empty():
		remove_layer(layer_name)
		return true
	return set_layer_texture(layer_name, texture_path, frame_size, layout, layer_z, layer_offset)

func remove_layer(layer_name: String) -> void:
	if not layers.has(layer_name): return
	(layers[layer_name]["sprite"] as AnimatedSprite2D).queue_free()
	layers.erase(layer_name)

func set_layer_visible(layer_name: String, is_visible: bool) -> void:
	if layers.has(layer_name):
		(layers[layer_name]["sprite"] as AnimatedSprite2D).visible = is_visible

func play_state(state_name: String, force_restart: bool = false) -> void:
	current_state = state_name
	for layer_name in layers:
		_apply_animation(layers[layer_name]["sprite"], force_restart)

func set_facing_from_vector(direction: Vector2) -> void:
	if direction.length_squared() < 0.001: return
	var angle := fposmod(direction.angle() + PI / 8.0, TAU)
	var index := int(round(angle / (PI / 4.0))) % 8
	var map := ["east", "south_east", "south", "south_west", "west", "north_west", "north", "north_east"]
	current_facing = map[index]
	for layer_name in layers:
		_apply_animation(layers[layer_name]["sprite"])

func play_one_shot(state_name: String, lock_seconds: float = 0.18) -> void:
	_one_shot_lock = maxf(0.05, lock_seconds)
	play_state(state_name, true)

func play_hit(lock_seconds: float = 0.32) -> void:
	_hit_lock = maxf(0.05, lock_seconds)
	_one_shot_lock = 0.0
	play_state("hit", true)

func _apply_animation(sprite: AnimatedSprite2D, force_restart: bool = false) -> void:
	if sprite.sprite_frames == null: return
	var directional := current_state + "_" + current_facing
	var chosen := directional if sprite.sprite_frames.has_animation(directional) else current_state
	if not sprite.sprite_frames.has_animation(chosen): return
	if force_restart or sprite.animation != chosen:
		sprite.play(chosen)