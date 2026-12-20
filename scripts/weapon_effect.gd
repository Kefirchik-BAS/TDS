extends Node2D
## Short-lived muzzle flash and physically ejected shell casing effects, drawn with native 2D primitives.

signal casing_landed(at: Vector2)

enum EffectKind { MUZZLE, CASING, TRACER }
var kind: EffectKind = EffectKind.MUZZLE
var travel_direction := Vector2.RIGHT
var lifetime := 0.16
var elapsed := 0.0
var velocity := Vector2.ZERO

func _ready() -> void:
    z_index = 20 if kind == EffectKind.MUZZLE else 8
    rotation = travel_direction.angle()
    queue_redraw()

func _process(delta: float) -> void:
    elapsed += delta
    if kind == EffectKind.CASING:
        position += velocity * delta
        velocity = velocity.lerp(Vector2(0.0, 100.0), delta * 2.4)
        rotation += delta * 22.0
    if elapsed >= lifetime:
        if kind == EffectKind.CASING:
            casing_landed.emit(global_position)
        queue_free()
    else:
        queue_redraw()

func _draw() -> void:
    var fade := clampf(1.0 - elapsed / lifetime, 0.0, 1.0)
    match kind:
        EffectKind.MUZZLE:
            var pulse := 0.8 + 0.2 * sin(elapsed * 95.0)
            draw_circle(Vector2.ZERO, 12.0 * fade, Color(1.0, 0.48, 0.12, 0.18 * fade))
            draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(24 * pulse, -7), Vector2(15, 0), Vector2(24 * pulse, 7)]), Color(1.0, 0.65, 0.22, fade))
            draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(16, -3), Vector2(29, 0), Vector2(16, 3)]), Color(1.0, 0.92, 0.62, fade))
            draw_circle(Vector2(4, 0), 4.0 * fade, Color(1.0, 0.98, 0.8, fade))
            for i in range(5):
                var angle := TAU * float(i) / 5.0 + elapsed * 9.0
                draw_line(Vector2.RIGHT.rotated(angle) * 9.0, Vector2.RIGHT.rotated(angle) * 16.0, Color(1.0, 0.72, 0.28, fade), 1.6)
        EffectKind.CASING:
            draw_rect(Rect2(Vector2(-6.5, -2.5) + Vector2(1.2, 1.4), Vector2(13.0, 5.0)), Color(0.02, 0.02, 0.01, 0.48 * fade))
            draw_rect(Rect2(Vector2(-6.5, -2.5), Vector2(13.0, 5.0)), Color(0.78, 0.52, 0.16, fade))
            draw_rect(Rect2(Vector2(-3.5, -1.2), Vector2(7.5, 2.4)), Color(1.0, 0.82, 0.38, fade))
            draw_line(Vector2(-5.0, -1.6), Vector2(4.8, -1.6), Color(1.0, 0.94, 0.66, fade), 1.0)
            draw_circle(Vector2(-5.5, 0.0), 1.5, Color(0.38, 0.22, 0.07, fade))
        EffectKind.TRACER:
            draw_line(Vector2.ZERO, Vector2(26, 0), Color(1.0, 0.75, 0.3, fade), 3.0)
            draw_line(Vector2(0, -1), Vector2(24, -1), Color(1.0, 0.96, 0.72, fade), 1.0)
