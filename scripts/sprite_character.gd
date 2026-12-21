extends Node2D
## Renderer for the original Top Down Survivor sprite sequences.
## The source pack separates the feet from the armed upper-body animation.
## Both layers are animated from the original numbered PNG frames.

const SOURCE := "res://assets/characters/top_down_survivor/source/Top_Down_Survivor/"
const DEFAULT_WEAPON := "rifle"
const FEET_OFFSET := Vector2(-28.0, 45.0)
const WALK_FPS := 14.0
const RUN_FPS := 18.0
const IDLE_FPS := 10.0
const ACTION_FPS := 18.0

var state := "idle"
var frame_clock := 0.0
var state_lock := 0.0
var is_enemy := false
var weapon_type := DEFAULT_WEAPON
var _upper: AnimatedSprite2D
var _feet: AnimatedSprite2D

func _ready() -> void:
	# Source frames are ~253 px wide; scale the complete rig to the existing game-world character size.
	scale = Vector2(0.42, 0.42)
	_upper = AnimatedSprite2D.new()
	_upper.name = "UpperBody"
	_upper.centered = true
	_upper.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_upper.z_index = 2
	add_child(_upper)

	_feet = AnimatedSprite2D.new()
	_feet.name = "Feet"
	_feet.centered = true
	_feet.position = FEET_OFFSET
	_feet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_feet.z_index = 1
	add_child(_feet)

	_build_animations()
	_play_state("idle")

func _build_animations() -> void:
	var upper_frames := SpriteFrames.new()
	upper_frames.remove_animation("default")
	_add_sequence(upper_frames, "idle", _upper_path("idle"), 20, IDLE_FPS, true)
	_add_sequence(upper_frames, "move", _upper_path("move"), 20, WALK_FPS, true)
	_add_sequence(upper_frames, "reload", _upper_path("reload"), _reload_count(), ACTION_FPS, false)
	_add_sequence(upper_frames, "shoot", _upper_path("shoot"), _shoot_count(), ACTION_FPS, false)
	_add_sequence(upper_frames, "melee", _upper_path("meleeattack"), 15, ACTION_FPS, false)
	_upper.sprite_frames = upper_frames

	var feet_frames := SpriteFrames.new()
	feet_frames.remove_animation("default")
	_add_sequence(feet_frames, "idle", SOURCE + "feet/idle/survivor-idle_%d.png", 1, IDLE_FPS, true)
	_add_sequence(feet_frames, "walk", SOURCE + "feet/walk/survivor-walk_%d.png", 20, WALK_FPS, true)
	_add_sequence(feet_frames, "run", SOURCE + "feet/run/survivor-run_%d.png", 20, RUN_FPS, true)
	_add_sequence(feet_frames, "strafe_left", SOURCE + "feet/strafe_left/survivor-strafe_left_%d.png", 20, WALK_FPS, true)
	_add_sequence(feet_frames, "strafe_right", SOURCE + "feet/strafe_right/survivor-strafe_right_%d.png", 20, WALK_FPS, true)
	_feet.sprite_frames = feet_frames

func _upper_path(animation: String) -> String:
	var prefix := "survivor-" + animation + "_" + weapon_type + "_%d.png"
	return SOURCE + weapon_type + "/" + animation + "/" + prefix

func _reload_count() -> int:
	if weapon_type == "knife":
		return 0
	return 15 if weapon_type == "handgun" else 20

func _shoot_count() -> int:
	return 0 if weapon_type == "knife" else 3

func set_weapon_type(next_weapon: String) -> void:
	if next_weapon not in ["rifle", "handgun", "knife"] or weapon_type == next_weapon:
		return
	weapon_type = next_weapon
	_build_animations()
	_play_state("idle")

func _add_sequence(frames: SpriteFrames, animation: String, pattern: String, count: int, fps: float, loops: bool) -> void:
	if count <= 0:
		return
	frames.add_animation(animation)
	frames.set_animation_speed(animation, fps)
	frames.set_animation_loop(animation, loops)
	var loaded_count := 0
	for index in range(count):
		var path := pattern % index
		if not ResourceLoader.exists(path):
			continue
		var texture := load(path) as Texture2D
		if texture == null:
			continue
		frames.add_frame(animation, texture)
		loaded_count += 1
	if loaded_count == 0:
		push_warning("TopDownSurvivor: no source frames loaded for " + animation)

func _process(delta: float) -> void:
	if state_lock > 0.0:
		state_lock = maxf(0.0, state_lock - delta)
		if state_lock <= 0.0:
			_play_state("idle")
		return

func set_state(next_state: String, lock_seconds: float = 0.0) -> void:
	if next_state not in ["idle", "walk", "run", "shoot", "hit", "reload", "melee"]:
		return
	if state == next_state and lock_seconds <= 0.0:
		return
	state = next_state
	state_lock = maxf(0.0, lock_seconds)
	_play_state(next_state)

func _play_state(next_state: String) -> void:
	if not is_instance_valid(_upper) or not is_instance_valid(_feet):
		return
	var upper_animation := next_state
	var feet_animation := next_state
	match next_state:
		"walk":
			upper_animation = "move"
			feet_animation = "walk"
		"run":
			upper_animation = "move"
			feet_animation = "run"
		"hit":
			# The supplied pack has no dedicated hit reaction. Keep the authentic idle pose.
			upper_animation = "idle"
			feet_animation = "idle"
		"reload":
			upper_animation = "reload"
			feet_animation = "idle"
		"shoot":
			upper_animation = "shoot"
			feet_animation = "idle"
		"melee":
			upper_animation = "melee"
			feet_animation = "idle"
	if _upper.sprite_frames != null and _upper.sprite_frames.has_animation(upper_animation):
		_upper.play(upper_animation)
	else:
		_upper.play("idle")
	if _feet.sprite_frames != null and _feet.sprite_frames.has_animation(feet_animation):
		_feet.play(feet_animation)
	else:
		_feet.play("idle")

func is_locked() -> bool:
	return state_lock > 0.0

func set_facing(direction: Vector2) -> void:
	if direction.length_squared() <= 0.001:
		return
	# The original art points to screen-right; rotate the complete layered rig to aim.
	rotation = direction.angle()

