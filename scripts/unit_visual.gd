extends Node2D
## Temporary high-contrast top-down soldier artwork, designed to be replaced by sprite atlases.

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
	queue_redraw()

func _draw() -> void:
	var stride := sin(animation_time * (13.0 if moving else 2.2)) * (5.0 if moving else 0.7)
	var body := Color("#a65d50") if is_enemy else Color("#687b62")
	var vest := Color("#654c40") if is_enemy else Color("#3d5147")
	var dark := Color("#252b28")
	var cloth := Color("#303a35")
	if hit_flash > 0.0:
		body = Color("#f0c4b0")
		vest = Color("#d68a78")

	# Ground shadow and boots.
	_draw_ellipse(Vector2(-1, 5), Vector2(13, 19), Color(0.02, 0.025, 0.02, 0.42))
	_draw_limb(Vector2(-5, 5), Vector2(-7 + stride, 15), dark, 6.0)
	_draw_limb(Vector2(5, 5), Vector2(7 - stride, 15), dark, 6.0)
	draw_line(Vector2(-7 + stride, 15), Vector2(-10 + stride, 17), Color("#a18b68"), 4.0)
	draw_line(Vector2(7 - stride, 15), Vector2(10 - stride, 17), Color("#a18b68"), 4.0)

	# Arms move opposite to the legs.
	_draw_limb(Vector2(-7, -5), Vector2(-12 - stride * 0.55, 5), body.darkened(0.12), 6.0)
	_draw_limb(Vector2(7, -5), Vector2(12 + stride * 0.55, 5), body.darkened(0.12), 6.0)
	draw_circle(Vector2(-12 - stride * 0.55, 5), 3.0, Color("#b49b79"))
	draw_circle(Vector2(12 + stride * 0.55, 5), 3.0, Color("#b49b79"))

	# Torso, shoulder panels and tactical vest.
	draw_set_transform(Vector2(0, -1.5 + sin(animation_time * 7.0) * (1.0 if moving else 0.25)), 0.0, Vector2.ONE)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -11), Vector2(-6, -15), Vector2(6, -15),
		Vector2(8, -11), Vector2(7, 7), Vector2(-7, 7)
	]), body)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-6, -10), Vector2(-4, -13), Vector2(4, -13),
		Vector2(6, -10), Vector2(5, 5), Vector2(-5, 5)
	]), vest)
	draw_rect(Rect2(-4, -8, 8, 3), Color("#8b7959"))
	draw_rect(Rect2(-5, -2, 4, 5), Color("#29352f"))
	draw_rect(Rect2(1, -2, 4, 5), Color("#29352f"))
	draw_line(Vector2(0, -12), Vector2(0, 5), Color(0.75, 0.72, 0.61, 0.5), 1.0)
	draw_set_transform(Vector2.ZERO)

	# Head, helmet and headset.
	draw_circle(Vector2(0, -17), 6.0, Color("#b99d7b"))
	draw_circle(Vector2(0, -18), 6.5, Color("#343d37") if not is_enemy else Color("#493a34"))
	draw_arc(Vector2(0, -18), 6.3, PI, TAU, 18, Color("#8c927d"), 1.5)
	draw_line(Vector2(-6, -17), Vector2(-8, -14), Color("#252b28"), 2.0)
	draw_circle(Vector2(5, -17), 1.4, Color("#c4b08a"))

	# Rifle silhouette points along local +X (toward the aim direction).
	draw_line(Vector2(7, -4), Vector2(25, -4), Color("#202522"), 4.5)
	draw_line(Vector2(10, -4), Vector2(25, -4), Color("#9b9b80"), 1.5)
	draw_rect(Rect2(12, -2, 4, 5), Color("#3d443b"))
	draw_line(Vector2(22, -4), Vector2(27, -4), Color("#171c1a"), 2.0)

func _draw_limb(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	draw_line(from + Vector2(1, 1), to + Vector2(1, 1), Color(0.02, 0.02, 0.02, 0.35), width + 1.5)
	draw_line(from, to, color, width)
	draw_circle(to, width * 0.48, color)

func _draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	draw_colored_polygon(points, color)
