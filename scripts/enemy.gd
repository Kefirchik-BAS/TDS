extends CharacterBody2D
## Simple training target: follows the player and can be eliminated by bullets.

signal defeated

var target: Node2D
var health := 75
var max_health := 75
var move_speed := 72.0
var attack_distance := 34.0
var attack_cooldown := 0.0
var hit_flash := 0.0

func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 2
	collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 13.0
	collision.shape = shape
	add_child(collision)
	queue_redraw()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target) or (target.has_method("is_alive") and not target.is_alive()):
		velocity = Vector2.ZERO
		return
	var offset: Vector2 = target.global_position - global_position
	if offset.length() > attack_distance:
		velocity = offset.normalized() * move_speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	if offset.length() <= attack_distance and attack_cooldown <= 0.0:
		if target.has_method("take_damage"):
			target.take_damage(8)
		attack_cooldown = 0.8
	look_at(target.global_position)
	queue_redraw()

## Applies incoming projectile damage and removes defeated targets.
func take_damage(amount: int) -> void:
	if amount <= 0 or health <= 0:
		return
	health = maxi(0, health - amount)
	hit_flash = 0.09
	if health == 0:
		defeated.emit()
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var body_color := Color("#e6b29a") if hit_flash > 0.0 else Color("#a65d50")
	draw_circle(Vector2.ZERO, 14.0, Color("#3d2927"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(13, 0), Vector2(5, -10), Vector2(-9, -9),
		Vector2(-13, 0), Vector2(-9, 9), Vector2(5, 10)
	]), body_color)
	draw_circle(Vector2(2, 0), 4.0, Color("#e0c5a2"))
	var bar_width := 34.0
	draw_rect(Rect2(Vector2(-bar_width * 0.5, -25), Vector2(bar_width, 4)), Color("#211f1d"))
	draw_rect(Rect2(Vector2(-bar_width * 0.5, -25), Vector2(bar_width * float(health) / float(max_health), 4)), Color("#bd6254"))
