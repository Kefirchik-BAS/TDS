extends Node2D
## Temporary overhead soldier silhouettes, aligned to the actor's actual facing.

@export var is_enemy := false
var moving := false
var animation_time := 0.0
var hit_flash := 0.0

func _process(delta: float) -> void:
	animation_time += delta
	hit_flash = maxf(0.0, hit_flash - delta)
	var actor := get_parent()
	if actor is CharacterBody2D:
		moving = actor.velocity.length_squared() > 25.0
		var facing := Vector2.UP
		if is_enemy and actor.get("facing") is Vector2:
			facing = actor.get("facing")
		elif not is_enemy:
			facing = actor.get_global_mouse_position() - actor.global_position
		if facing.length_squared() > 0.01:
			global_rotation = facing.angle() + PI * 0.5
	queue_redraw()

func _draw() -> void:
	var stride := sin(animation_time * (13.0 if moving else 2.2)) * (4.0 if moving else 0.4)
	var cloth := Color("#a65d50") if is_enemy else Color("#77836a")
	var vest := Color("#654c40") if is_enemy else Color("#43564a")
	var dark := Color("#202724")
	var outline := Color("#111714")
	if hit_flash > 0.0:
		cloth = Color("#f0c4b0")
		vest = Color("#d68a78")

	# Soft ground shadow, boots and separated legs.
	_draw_ellipse(Vector2(1, 2), Vector2(12, 20), Color(0.01, 0.015, 0.012, 0.48))
	_draw_limb(Vector2(-4, 5), Vector2(-5 - stride, 15), dark, 6.5)
	_draw_limb(Vector2(4, 5), Vector2(5 + stride, 15), dark, 6.5)
	draw_line(Vector2(-5 - stride, 15), Vector2(-7 - stride, 18), Color("#9b896d"), 4.0)
	draw_line(Vector2(5 + stride, 15), Vector2(7 + stride, 18), Color("#9b896d"), 4.0)

	# Arms and gloves.
	_draw_limb(Vector2(-7, -7), Vector2(-12, 1 + stride * 0.35), cloth.darkened(0.18), 6.0)
	_draw_limb(Vector2(7, -7), Vector2(12, 1 - stride * 0.35), cloth.darkened(0.18), 6.0)
	draw_circle(Vector2(-12, 1 + stride * 0.35), 3.2, Color("#b09a78"))
	draw_circle(Vector2(12, 1 - stride * 0.35), 3.2, Color("#b09a78"))

	# Torso with shoulder outline, vest panels and belt.
	var torso := PackedVector2Array([
		Vector2(-7, -13), Vector2(-5, -16), Vector2(5, -16),
		Vector2(7, -13), Vector2(7, 6), Vector2(5, 9),
		Vector2(-5, 9), Vector2(-7, 6)
	])
	draw_colored_polygon(torso, outline)
	var inner := PackedVector2Array([
		Vector2(-5.5, -12), Vector2(-4, -14), Vector2(4, -14),
		Vector2(5.5, -12), Vector2(5.5, 5), Vector2(4, 7),
		Vector2(-4, 7), Vector2(-5.5, 5)
	])
	draw_colored_polygon(inner, cloth)
	draw_rect(Rect2(-5, -8, 10, 11), vest)
	draw_rect(Rect2(-4, -7, 3, 5), vest.lightened(0.13))
	draw_rect(Rect2(1, -7, 3, 5), vest.lightened(0.13))
	draw_line(Vector2(-5, 2), Vector2(5, 2), Color("#b29b6d"), 2.0)
	draw_line(Vector2(0, -13), Vector2(0, 7), Color(0.78, 0.74, 0.62, 0.42), 1.0)

	# Headgear and face are kept distinct from the torso.
	draw_circle(Vector2(0, -19), 6.0, outline)
	draw_circle(Vector2(0, -19), 4.8, Color("#b99d7b"))
	draw_arc(Vector2(0, -20), 6.2, PI, TAU, 20, Color("#8f9982"), 2.4)
	draw_line(Vector2(-4, -17), Vector2(4, -17), Color("#665e4c"), 1.0)

	# Rifle lies on the soldier's forward axis instead of always pointing screen-right.
	draw_line(Vector2(0, -8), Vector2(0, -31), outline, 5.0)
	draw_line(Vector2(-1, -12), Vector2(-1, -29), Color("#8c9482"), 1.5)
	draw_rect(Rect2(-2.2, -15, 4.4, 7), Color("#303a34"))
	draw_line(Vector2(-3, -9), Vector2(3, -9), Color("#171d1a"), 2.0)
	draw_circle(Vector2.ZERO, 1.5, Color("#d0b77d"))

func _draw_limb(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	draw_line(from + Vector2(1, 1), to + Vector2(1, 1), Color(0.02, 0.02, 0.02, 0.42), width + 1.5)
	draw_line(from, to, color, width)
	draw_circle(to, width * 0.48, color)

func _draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(28):
		var angle := TAU * float(i) / 28.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	draw_colored_polygon(points, color)
