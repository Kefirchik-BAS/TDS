extends Node2D
## Persistent ground and surface decal. Removed only when the current level is reloaded.

enum MarkKind { BULLET, BLOOD, EXPLOSION, CASING }
var kind: MarkKind = MarkKind.BULLET
var surface_normal := Vector2.UP
var scale_factor := 1.0
var seed_value := 1

func _ready() -> void:
	z_index = 5 if kind == MarkKind.CASING else 2
	rotation = surface_normal.angle() if kind == MarkKind.BULLET or kind == MarkKind.CASING else 0.0
	queue_redraw()

func _draw() -> void:
	match kind:
		MarkKind.BULLET: _draw_bullet_mark()
		MarkKind.BLOOD: _draw_blood()
		MarkKind.EXPLOSION: _draw_explosion()
		MarkKind.CASING: _draw_casing()

func _draw_bullet_mark() -> void:
	var r := 4.8 * scale_factor
	draw_circle(Vector2.ZERO, r + 2.2, Color(0.55, 0.49, 0.38, 0.82))
	draw_circle(Vector2.ZERO, r + 0.8, Color(0.12, 0.115, 0.095, 0.98))
	draw_circle(Vector2.ZERO, r * 0.58, Color(0.018, 0.018, 0.016, 1.0))
	draw_arc(Vector2.ZERO, r + 3.2, 0.0, TAU, 28, Color(0.78, 0.7, 0.53, 0.68), 1.2)
	for i in range(5):
		var angle := TAU * float(i) / 5.0
		draw_line(Vector2.RIGHT.rotated(angle) * (r + 1.0), Vector2.RIGHT.rotated(angle) * (r + 4.0), Color(0.08, 0.075, 0.06, 0.8), 1.0)

func _draw_blood() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var pool_radius := 8.0 * scale_factor
	draw_circle(Vector2(1.0, 1.5), pool_radius + 2.0, Color(0.025, 0.012, 0.012, 0.55))
	draw_circle(Vector2.ZERO, pool_radius, Color(0.25, 0.012, 0.018, 0.88))
	draw_circle(Vector2(-1.0, -1.0), pool_radius * 0.58, Color(0.48, 0.025, 0.028, 0.78))
	for i in range(18):
		var angle := rng.randf_range(0.0, TAU)
		var dist := rng.randf_range(7.0, 24.0) * scale_factor
		var radius := rng.randf_range(1.5, 4.0) * scale_factor
		var point := Vector2.RIGHT.rotated(angle) * dist
		var stretch := rng.randf_range(0.55, 1.0)
		draw_set_transform(point, angle, Vector2(1.0, stretch))
		draw_circle(Vector2.ZERO, radius, Color(0.42, 0.018, 0.025, 0.9))
		draw_set_transform(Vector2.ZERO)
	for i in range(5):
		var angle := rng.randf_range(0.0, TAU)
		var point := Vector2.RIGHT.rotated(angle) * rng.randf_range(10.0, 18.0) * scale_factor
		draw_circle(point, rng.randf_range(1.0, 1.8) * scale_factor, Color(0.56, 0.035, 0.035, 0.88))

func _draw_explosion() -> void:
	var r := 28.0 * scale_factor
	draw_circle(Vector2.ZERO, r, Color(0.035, 0.03, 0.025, 0.5))
	draw_arc(Vector2.ZERO, r * 0.68, 0, TAU, 40, Color(0.13, 0.11, 0.085, 0.8), 6.0 * scale_factor)
	draw_arc(Vector2.ZERO, r, 0.2, TAU - 0.2, 40, Color(0.025, 0.023, 0.02, 0.7), 2.0)
	for i in range(11):
		var a := TAU * float(i) / 11.0
		draw_line(Vector2.RIGHT.rotated(a) * r * 0.7, Vector2.RIGHT.rotated(a + 0.07) * r * 1.35, Color(0.08, 0.065, 0.05, 0.7), 2.0)

func _draw_casing() -> void:
	draw_set_transform(Vector2.ZERO, surface_normal.angle(), Vector2.ONE)
	draw_rect(Rect2(Vector2(-7.0, -2.4), Vector2(14.0, 4.8)), Color(0.035, 0.025, 0.012, 0.9))
	draw_rect(Rect2(Vector2(-6.0, -1.7), Vector2(12.0, 3.4)), Color("#b88732"))
	draw_rect(Rect2(Vector2(-3.2, -0.85), Vector2(7.0, 1.7)), Color("#f0ca69"))
	draw_line(Vector2(-5.0, -1.1), Vector2(4.5, -1.1), Color("#ffe39a"), 0.9)
	draw_circle(Vector2(-5.7, 0.0), 1.4, Color("#6f4a1d"))
	draw_set_transform(Vector2.ZERO)
