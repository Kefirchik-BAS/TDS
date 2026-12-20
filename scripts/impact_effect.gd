extends Node2D
## Short-lived blood spray or dust burst at a projectile impact.

var organic := false
var dust := false
var elapsed := 0.0
var lifetime := 0.42
var seed_value := 1

func _ready() -> void:
    z_index = 18
    seed_value = int(absf(global_position.x * 13.0 + global_position.y * 29.0))
    lifetime = 0.46 if dust else (0.38 if organic else 0.24)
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

    if organic:
        # Blood droplets travel outward from the actual hit point.
        draw_circle(Vector2.ZERO, 4.0 + progress * 5.0, Color(0.24, 0.015, 0.012, 0.55 * fade))
        for i in range(15):
            var angle := TAU * float(i) / 15.0 + rng.randf_range(-0.18, 0.18)
            var distance := lerpf(3.0, 24.0, progress) * rng.randf_range(0.72, 1.18)
            var point := Vector2.RIGHT.rotated(angle) * distance
            var radius := rng.randf_range(1.2, 3.2) * (1.0 - progress * 0.22)
            draw_line(Vector2.ZERO, point, Color(0.38, 0.025, 0.02, 0.52 * fade), 1.2 * fade)
            draw_circle(point, radius, Color(0.55, 0.035, 0.025, 0.88 * fade))
    elif dust:
        # A soft expanding cloud plus individual grit particles.
        for i in range(10):
            var angle := TAU * float(i) / 10.0 + rng.randf_range(-0.25, 0.25)
            var distance := lerpf(2.0, 20.0, progress) * rng.randf_range(0.65, 1.2)
            var point := Vector2.RIGHT.rotated(angle) * distance
            var radius := (4.0 + 5.0 * sin(progress * PI)) * rng.randf_range(0.65, 1.25)
            draw_circle(point, radius, Color(0.56, 0.53, 0.43, 0.25 * fade))
            draw_circle(point + Vector2(1.0, -1.0), radius * 0.48, Color(0.76, 0.7, 0.55, 0.28 * fade))
        for i in range(5):
            var angle := TAU * float(i) / 5.0 + 0.4
            var start := Vector2.RIGHT.rotated(angle) * 2.0
            var finish := Vector2.RIGHT.rotated(angle) * (8.0 + progress * 12.0)
            draw_line(start, finish, Color(0.72, 0.64, 0.46, 0.58 * fade), 1.3 * fade)
    else:
        for i in range(8):
            var angle := TAU * float(i) / 8.0 + rng.randf_range(-0.2, 0.2)
            var length := rng.randf_range(7.0, 17.0) * (0.5 + fade)
            var start := Vector2.RIGHT.rotated(angle) * 2.0
            var finish := Vector2.RIGHT.rotated(angle) * length
            draw_line(start, finish, Color(1.0, 0.68, 0.25, fade), 2.2 * fade)
        draw_circle(Vector2.ZERO, 3.0 * fade, Color(1.0, 0.9, 0.56, fade))
