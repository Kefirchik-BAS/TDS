extends Node2D
## Procedural permanent combat decal. It has no lifetime and is removed only with the level.

enum MarkKind { BULLET, BLOOD, EXPLOSION, CASING }

var kind: MarkKind = MarkKind.BULLET
var surface_normal := Vector2.UP
var scale_factor := 1.0
var seed_value := 1

func _ready() -> void:
	z_index = 5 if kind == MarkKind.CASING else 2
	rotation = surface_normal.angle() if kind == MarkKind.BULLET else 0.0
	queue_redraw()

func _draw() -> void:
	match kind:
		MarkKind.BULLET:
			_draw_bullet_mark()
		MarkKind.BLOOD:
			_draw_blood()
		MarkKind.EXPLOSION:
			_draw_explosion()
		MarkKind.CASING:
			_draw_casing()

func _draw_bullet_mark() -> void:
	var radius := 3.2 * scale_factor
	draw_circle(Vector2.ZERO, radius + 1.0, Color(0.10, 0.09, 0.08, 0.9))
	draw_circle(Vector2.ZERO, radius, Color(0.025, 0.025, 0.023, 0.95))
	draw_arc(Vector2.ZERO, radius + 2.0, 0.0, TAU, 20, Color(0.45, 0.43, 0.37, 0.45), 0.8)

func _draw_blood() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in range(8):
		var angle := rng.randf_range(0.0, TAU)
		var distance := rng.randf_range(1.0, 10.0) * scale_factor
		var radius := rng.randf_range(1.8, 4.8) * scale_factor
		var offset := Vector2.RIGHT.rotated(angle) * distance
		draw_set_transform(offset, angle, Vector2(1.0, rng.randf_range(0.45, 0.85)))
		draw_circle(Vector2.ZERO, radius, Color(0.38, 0.035, 0.025, 0.82))
		draw_set_transform(Vector2.ZERO)

func _draw_explosion() -> void:
	var radius := 25.0 * scale_factor
	draw_circle(Vector2.ZERO, radius, Color(0.055, 0.05, 0.045, 0.48))
	draw_arc(Vector2.ZERO, radius * 0.72, 0.0, TAU, 36, Color(0.12, 0.105, 0.085, 0.72), 5.0 * scale_factor)
	draw_arc(Vector2.ZERO, radius, 0.2, TAU - 0.2, 40, Color(0.035, 0.032, 0.03, 0.65), 2.0)
	for i in range(9):
		var angle := TAU * float(i) / 9.0
		var start := Vector2.RIGHT.rotated(angle) * radius * 0.7
		var finish := Vector2.RIGHT.rotated(angle + 0.08) * radius * rng_radius(i)
		draw_line(start, finish, Color(0.08, 0.07, 0.06, 0.65), 2.0)

func rng_radius(index: int) -> float:
	return (0.9 + float((index * 37) % 18) / 30.0) * scale_factor * 30.0

func _draw_casing() -> void:
	draw_set_transform(Vector2.ZERO, rotation, Vector2.ONE)
	draw_rounded_rect(Rect2(-Vector2(4.0, 1.5), Vector2(8.0, 3.0)), Color("#9b7739"), 1.2)
	draw_line(Vector2(-2.0, -0.5), Vector2(2.0, -0.5), Color("#e0c47c"), 0.8)
