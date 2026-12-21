extends RigidBody2D
## Physical spent casing with a short, controlled bounce and spin.
enum EffectKind { MUZZLE, CASING, TRACER }
var kind: EffectKind = EffectKind.MUZZLE
var travel_direction := Vector2.RIGHT
var lifetime := 0.14
var elapsed := 0.0
var velocity := Vector2.ZERO
var shooter: CollisionObject2D
var _slow_time := 0.0
var _settled := false
const MUZZLE_FLASH_TEXTURE := preload("res://assets/characters/top_down_survivor/spine_source/Survivor Spine/images/muzzle_flash_01.png")
func _ready() -> void:
	if kind == EffectKind.CASING:
		collision_layer = 0
		collision_mask = 3
		gravity_scale = 0.0
		linear_damp = 4.2
		angular_damp = 3.2
		can_sleep = true
		continuous_cd = RigidBody2D.CCD_MODE_CAST_RAY
		var material := PhysicsMaterial.new()
		material.friction = 0.96
		material.bounce = 0.04
		physics_material_override = material
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(7.0, 3.0)
		collision.shape = shape
		add_child(collision)
		if is_instance_valid(shooter):
			add_collision_exception_with(shooter)
		linear_velocity = velocity
		angular_velocity = randf_range(-18.0, 18.0)
		# Ejected brass must render over the weapon artwork.
		z_index = 30
		z_as_relative = false
		queue_redraw()
		return
	z_index = 40
	rotation = travel_direction.angle()
	if kind == EffectKind.MUZZLE:
		lifetime = 0.095
	queue_redraw()
func _physics_process(delta: float) -> void:
	if kind == EffectKind.CASING:
		if _settled:
			return
		if linear_velocity.length() < 7.0 and absf(angular_velocity) < 1.2:
			_slow_time += delta
		else:
			_slow_time = 0.0
		if _slow_time >= 0.24 or sleeping:
			linear_velocity = Vector2.ZERO
			angular_velocity = 0.0
			freeze = true
			_settled = true
		return
	elapsed += delta
	if elapsed >= lifetime:
		queue_free()
	else:
		queue_redraw()
func _draw() -> void:
	if kind == EffectKind.MUZZLE:
		var fade := clampf(1.0 - elapsed / lifetime, 0.0, 1.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.19, 0.19))
		draw_texture(MUZZLE_FLASH_TEXTURE, -MUZZLE_FLASH_TEXTURE.get_size() * 0.5, Color(1.0, 1.0, 1.0, fade))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif kind == EffectKind.TRACER:
		draw_line(Vector2.ZERO, Vector2(7, 0), Color(1.0, 0.78, 0.42, 0.72), 0.8)
	elif kind == EffectKind.CASING:
		draw_rect(Rect2(Vector2(-4.0, -1.35), Vector2(8.0, 2.7)), Color(0.10, 0.075, 0.04, 1.0))
		draw_rect(Rect2(Vector2(-3.3, -0.9), Vector2(6.6, 1.8)), Color(0.55, 0.39, 0.16, 1.0))
		draw_line(Vector2(-2.5, -0.45), Vector2(2.5, -0.45), Color(0.78, 0.65, 0.39, 0.9), 0.6)
		draw_circle(Vector2(-3.2, 0.0), 0.65, Color(0.28, 0.20, 0.10, 1.0))
