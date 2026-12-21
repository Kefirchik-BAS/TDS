extends Node2D
## Compact temporary spray/dust, drawn beneath the character.
var organic := false
var dust := false
var glass := false
var elapsed := 0.0
var lifetime := 0.34
var seed_value := 1
func _ready() -> void:
	z_index = 2
	seed_value = int(absf(global_position.x * 13.0 + global_position.y * 29.0))
	lifetime = 0.42 if glass else (0.38 if dust else 0.30)
	queue_redraw()
func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= lifetime:
		queue_free()
	else:
		queue_redraw()
func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var fade := clampf(1.0 - elapsed / lifetime, 0.0, 1.0)
	var progress := clampf(elapsed / lifetime, 0.0, 1.0)
	if glass:
		for i in range(10):
			var angle := TAU * float(i) / 10.0 + rng.randf_range(-0.22, 0.22)
			var direction := Vector2.RIGHT.rotated(angle)
			var start := direction * rng.randf_range(2.0, 5.0)
			var finish := direction * rng.randf_range(9.0, 24.0) * (0.35 + progress)
			draw_line(start, finish, Color(0.62, 0.86, 0.88, 0.86 * fade), rng.randf_range(0.8, 1.8))
	elif organic:
		for i in range(9):
			var angle := TAU * float(i) / 9.0 + rng.randf_range(-0.3, 0.3)
			var distance := lerpf(2.0, 16.0, progress) * rng.randf_range(0.65, 1.0)
			var point := Vector2.RIGHT.rotated(angle) * distance
			draw_circle(point, rng.randf_range(0.9, 1.8), Color(0.42, 0.018, 0.022, 0.78 * fade))
	elif dust:
		for i in range(7):
			var angle := TAU * float(i) / 7.0 + rng.randf_range(-0.25, 0.25)
			var point := Vector2.RIGHT.rotated(angle) * lerpf(2.0, 14.0, progress)
			draw_circle(point, 2.5 * (1.0 - progress * 0.35), Color(0.56, 0.53, 0.43, 0.22 * fade))
	else:
		for i in range(6):
			var angle := TAU * float(i) / 6.0 + rng.randf_range(-0.2, 0.2)
			var finish := Vector2.RIGHT.rotated(angle) * (5.0 + progress * 8.0)
			draw_line(Vector2.ZERO, finish, Color(1.0, 0.68, 0.25, fade), 1.0 * fade)
