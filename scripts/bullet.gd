extends Area2D
## Fast projectile that damages enemies and removes itself on impact.

var direction := Vector2.RIGHT
var speed := 900.0
var damage := 25
var lifetime := 1.15

func _ready() -> void:
	collision_layer = 4
	# Enemies use layer 2; arena walls and the player use layer 1.
	collision_mask = 3
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 3.0
	collision.shape = shape
	add_child(collision)
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	queue_redraw()

func _physics_process(delta: float) -> void:
	global_position += direction.normalized() * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.has_method("take_damage"):
		area.take_damage(damage)
	queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 3.0, Color("#f4d28a"))
