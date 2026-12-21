extends Node2D
## Small, subdued combat decals rendered above surfaces but below characters.
enum MarkKind { BULLET, BLOOD, EXPLOSION, CASING, PUDDLE }
var kind: MarkKind = MarkKind.BULLET
var surface_normal := Vector2.UP
var scale_factor := 1.0
var seed_value := 1

func _ready() -> void:
	z_index = 1 if kind == MarkKind.PUDDLE else 3
	z_as_relative = false
	rotation = surface_normal.angle() if kind == MarkKind.BULLET or kind == MarkKind.CASING else 0.0
	queue_redraw()

func _draw() -> void:
	match kind:
		MarkKind.BULLET: _draw_bullet_mark()
		MarkKind.BLOOD: _draw_blood()
		MarkKind.PUDDLE: _draw_puddle()
		MarkKind.EXPLOSION: _draw_explosion()
		MarkKind.CASING: _draw_casing()

func _draw_bullet_mark() -> void:
	var r := 2.2 * scale_factor
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.72))
	draw_circle(Vector2.ZERO, r + 0.8, Color(0.35, 0.32, 0.27, 0.58))
	draw_circle(Vector2.ZERO, r, Color(0.055, 0.052, 0.045, 0.96))
	draw_circle(Vector2.ZERO, r * 0.48, Color(0.012, 0.012, 0.01, 0.98))
	draw_set_transform(Vector2.ZERO)

func _draw_blood() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in range(8):
		var angle := rng.randf_range(0.0, TAU)
		var dist := rng.randf_range(2.0, 15.0) * scale_factor
		var radius := rng.randf_range(0.8, 1.8) * scale_factor
		var point := Vector2.RIGHT.rotated(angle) * dist
		draw_set_transform(point, angle, Vector2(rng.randf_range(0.8, 1.5), 1.0))
		draw_circle(Vector2.ZERO, radius, Color(0.30, 0.018, 0.022, 0.72))
		draw_set_transform(Vector2.ZERO)

func _draw_explosion() -> void:
	var r := 18.0 * scale_factor
	draw_circle(Vector2.ZERO, r, Color(0.035, 0.03, 0.025, 0.38))
	draw_arc(Vector2.ZERO, r * 0.68, 0, TAU, 32, Color(0.13, 0.11, 0.085, 0.65), 3.0 * scale_factor)

func _draw_casing() -> void:
	draw_rect(Rect2(Vector2(-4.0, -1.35), Vector2(8.0, 2.7)), Color(0.10, 0.075, 0.04, 0.9))
	draw_rect(Rect2(Vector2(-3.3, -0.9), Vector2(6.6, 1.8)), Color(0.55, 0.39, 0.16, 0.92))
	draw_line(Vector2(-2.5, -0.45), Vector2(2.5, -0.45), Color(0.78, 0.65, 0.39, 0.8), 0.6)
	draw_circle(Vector2(-3.2, 0.0), 0.65, Color(0.28, 0.20, 0.10, 0.9))

func _draw_puddle() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.68))
	var points := PackedVector2Array()
	for i in range(32):
		var angle := TAU * float(i) / 32.0
		var wobble := rng.randf_range(0.88, 1.12)
		points.append(Vector2(cos(angle) * 23.0 * scale_factor * wobble, sin(angle) * 17.0 * scale_factor * wobble))
	draw_colored_polygon(points, Color(0.16, 0.008, 0.015, 0.88))
	draw_circle(Vector2(-5.0, -1.0), 8.0 * scale_factor, Color(0.25, 0.012, 0.022, 0.72))
	draw_circle(Vector2(8.0, 3.0), 6.0 * scale_factor, Color(0.20, 0.006, 0.016, 0.78))
	draw_set_transform(Vector2.ZERO)
