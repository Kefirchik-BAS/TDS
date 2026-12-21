extends RigidBody2D
## Physical spent casing. It is simulated until friction brings it to rest,
## then frozen in place so it remains visible without fading or respawning.

enum EffectKind { MUZZLE, CASING, TRACER }

var kind: EffectKind = EffectKind.MUZZLE
var travel_direction := Vector2.RIGHT
var lifetime := 0.14
var elapsed := 0.0
var velocity := Vector2.ZERO
var shooter: CollisionObject2D
var _slow_time := 0.0
var _settled := false

func _ready() -> void:
	if kind == EffectKind.CASING:
		collision_layer = 0
		collision_mask = 3
		gravity_scale = 0.0
		linear_damp = 3.8
		angular_damp = 5.5
		can_sleep = true
		continuous_cd = RigidBody2D.CCD_MODE_CAST_RAY
		var material := PhysicsMaterial.new()
		material.friction = 0.9
		material.bounce = 0.16
		physics_material_override = material
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(7.0, 3.0)
		collision.shape = shape
		add_child(collision)
		if is_instance_valid(shooter):
			add_collision_exception_with(shooter)
		linear_velocity = velocity
		angular_velocity = randf_range(-17.0, 17.0)
		z_index = 1
		z_as_relative = false
		queue_redraw()
		return
	z_index = 20
	rotation = travel_direction.angle()
	queue_redraw()

func _physics_process(delta: float) -> void:
	if kind == EffectKind.CASING:
		if _settled:
			return
		if linear_velocity.length() < 9.0 and absf(angular_velocity) < 1.0:
			_slow_time += delta
		else:
			_slow_time = 0.0
		if _slow_time >= 0.18 or sleeping:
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
		var pulse := 0.8 + 0.2 * sin(elapsed * 95.0)
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(18 * pulse, -4), Vector2(24 * pulse, 0), Vector2(18 * pulse, 4)]), Color(1.0, 0.65, 0.22, fade))
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(13, -2), Vector2(20, 0), Vector2(13, 2)]), Color(1.0, 0.92, 0.62, fade))
	elif kind == EffectKind.TRACER:
		draw_line(Vector2.ZERO, Vector2(7, 0), Color(1.0, 0.78, 0.42, 0.72), 0.8)
	elif kind == EffectKind.CASING:
		draw_rect(Rect2(Vector2(-4.0, -1.35), Vector2(8.0, 2.7)), Color(0.10, 0.075, 0.04, 1.0))
		draw_rect(Rect2(Vector2(-3.3, -0.9), Vector2(6.6, 1.8)), Color(0.55, 0.39, 0.16, 1.0))
		draw_line(Vector2(-2.5, -0.45), Vector2(2.5, -0.45), Color(0.78, 0.65, 0.39, 0.9), 0.6)
		draw_circle(Vector2(-3.2, 0.0), 0.65, Color(0.28, 0.20, 0.10, 1.0))
