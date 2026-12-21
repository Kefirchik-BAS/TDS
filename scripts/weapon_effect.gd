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
var _flight_elapsed := 0.0
var _casing_sound_played := false
var initial_spin := 0.0

func _ready() -> void:
	if kind == EffectKind.CASING:
		collision_layer = 0
		collision_mask = 3
		gravity_scale = 0.0
		linear_damp = 2.1
		angular_damp = 0.55
		can_sleep = true
		contact_monitor = true
		max_contacts_reported = 4
		body_entered.connect(_on_casing_body_entered)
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
		# Keep the casing aligned with the bolt during its initial visible ejection.
		rotation = travel_direction.angle()
		angular_velocity = initial_spin
		# The casing briefly passes over the weapon, then drops to the floor layer.
		z_index = 30
		z_as_relative = false
		queue_redraw()
		return
	z_index = 40
	rotation = travel_direction.angle()
	if kind == EffectKind.MUZZLE:
		lifetime = 0.095
		var glow := PointLight2D.new()
		glow.color = Color(1.0, 0.72, 0.38, 1.0)
		glow.energy = 1.35
		glow.texture_scale = 0.92
		glow.blend_mode = Light2D.BLEND_MODE_ADD
		glow.shadow_enabled = false
		glow.texture = load("res://assets/vfx/soft_radial_light.svg") as Texture2D
		add_child(glow)
	queue_redraw()
func _physics_process(delta: float) -> void:
	if kind == EffectKind.CASING:
		_flight_elapsed += delta
		if _flight_elapsed >= 1.0 and z_index != 0:
			z_index = 0
		if _settled:
			return
		# In the top-down plane there is no gravity/floor contact; play the brass
		# clink once its initial slide has visibly slowed, unless a wall hit it first.
		if not _casing_sound_played and _flight_elapsed >= 0.55 and linear_velocity.length() < 45.0:
			_play_casing_impact()
		if linear_velocity.length() < 7.0 and absf(angular_velocity) < 1.2:
			_slow_time += delta
		else:
			_slow_time = 0.0
		if _slow_time >= 0.24 or sleeping:
			_play_casing_impact()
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
func _on_casing_body_entered(_body: Node) -> void:
	if kind == EffectKind.CASING:
		_play_casing_impact()

func _play_casing_impact() -> void:
	if _casing_sound_played:
		return
	_casing_sound_played = true
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null and audio.has_method("play_casing_impact"):
		audio.call("play_casing_impact", global_position, -25.0)

func _draw() -> void:
	if kind == EffectKind.MUZZLE:
		var fade := clampf(1.0 - elapsed / lifetime, 0.0, 1.0)
		var core := PackedVector2Array([Vector2(-2,-3), Vector2(7,-2), Vector2(20,0), Vector2(7,2), Vector2(-2,3)])
		draw_colored_polygon(core, Color(1.0, 0.95, 0.68, fade))
		draw_circle(Vector2(2,0), 4.0, Color(1.0, 0.68, 0.25, 0.72 * fade))
		draw_line(Vector2.ZERO, Vector2(17,0), Color(1.0,0.96,0.75,fade), 2.0)
		draw_line(Vector2(0,-2), Vector2(11,-8), Color(1.0,0.72,0.32,0.75*fade), 1.5)
		draw_line(Vector2(0,2), Vector2(11,8), Color(1.0,0.72,0.32,0.75*fade), 1.5)
	elif kind == EffectKind.TRACER:
		draw_line(Vector2.ZERO, Vector2(7, 0), Color(1.0, 0.78, 0.42, 0.72), 0.8)
	elif kind == EffectKind.CASING:
		draw_rect(Rect2(Vector2(-4.0, -1.35), Vector2(8.0, 2.7)), Color(0.10, 0.075, 0.04, 1.0))
		draw_rect(Rect2(Vector2(-3.3, -0.9), Vector2(6.6, 1.8)), Color(0.55, 0.39, 0.16, 1.0))
		draw_line(Vector2(-2.5, -0.45), Vector2(2.5, -0.45), Color(0.78, 0.65, 0.39, 0.9), 0.6)
		draw_circle(Vector2(-3.2, 0.0), 0.65, Color(0.28, 0.20, 0.10, 1.0))
