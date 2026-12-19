extends CharacterBody2D
## Simple training target: follows the player and can be eliminated by bullets.

var target: Node2D
var health := 75
var move_speed := 72.0
var attack_distance := 34.0
var attack_cooldown := 0.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 13.0
	collision.shape = shape
	add_child(collision)
	queue_redraw()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var offset: Vector2 = target.global_position - global_position
	if offset.length() > attack_distance:
		velocity = offset.normalized() * move_speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if offset.length() <= attack_distance and attack_cooldown <= 0.0:
		target.take_damage(5)
		attack_cooldown = 0.8
	look_at(target.global_position)

## Applies incoming projectile damage and removes defeated targets.
func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 14.0, Color("#3d2927"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(13, 0), Vector2(5, -10), Vector2(-9, -9),
		Vector2(-13, 0), Vector2(-9, 9), Vector2(5, 10)
	]), Color("#a65d50"))
	draw_circle(Vector2(2, 0), 4.0, Color("#e0c5a2"))
