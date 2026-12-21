extends RefCounted
## Owns world-axis locomotion and cadence-based surface footsteps for the player.

const WALK_SPEED := 160.0
const RUN_SPEED := 255.0

var _footstep_timer := 0.0

func update(actor: CharacterBody2D, delta: float) -> Dictionary:
	var forward_input := float(Input.is_action_pressed("move_up")) - float(Input.is_action_pressed("move_down"))
	var strafe_input := float(Input.is_action_pressed("move_right")) - float(Input.is_action_pressed("move_left"))
	var input_vector := Vector2(strafe_input, -forward_input).normalized() if absf(forward_input) + absf(strafe_input) > 0.0 else Vector2.ZERO
	var is_running := Input.is_key_pressed(KEY_SHIFT)
	actor.velocity = input_vector * (RUN_SPEED if is_running else WALK_SPEED)
	actor.move_and_slide()
	if input_vector.length_squared() > 0.01:
		_footstep_timer -= delta
		if _footstep_timer <= 0.0:
			actor.call("_play_footstep", str(actor.call("_surface_material_at", actor.global_position)), -13.0)
			_footstep_timer = 0.29 if is_running else 0.42
	else:
		_footstep_timer = 0.08
	return {"input_vector": input_vector, "is_running": is_running}

func reset() -> void:
	_footstep_timer = 0.0
