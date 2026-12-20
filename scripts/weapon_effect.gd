extends Node2D
## Continuous casing flight; the landed decal uses the same subdued appearance.
signal casing_landed(at: Vector2)
enum EffectKind { MUZZLE, CASING, TRACER }
var kind: EffectKind = EffectKind.MUZZLE
var travel_direction := Vector2.RIGHT
var lifetime := 0.14
var elapsed := 0.0
var velocity := Vector2.ZERO
var gravity := Vector2(0.0, 260.0)
func _ready() -> void:
	z_index = 6 if kind == EffectKind.CASING else 20
	rotation = travel_direction.angle()
	queue_redraw()
func _process(delta: float) -> void:
	elapsed += delta
	if kind == EffectKind.CASING:
		global_position += velocity * delta
		velocity += gravity * delta
		rotation += delta * 15.0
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
			draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(18 * pulse, -4), Vector2(24 * pulse, 0), Vector2(18 * pulse, 4)]), Color(1.0, 0.65, 0.22, fade))
			draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(13, -2), Vector2(20, 0), Vector2(13, 2)]), Color(1.0, 0.92, 0.62, fade))
		EffectKind.CASING:
			draw_rect(Rect2(Vector2(-4.0, -1.35), Vector2(8.0, 2.7)), Color(0.10, 0.075, 0.04, 0.9 * fade))
			draw_rect(Rect2(Vector2(-3.3, -0.9), Vector2(6.6, 1.8)), Color(0.55, 0.39, 0.16, 0.92 * fade))
			draw_line(Vector2(-2.5, -0.45), Vector2(2.5, -0.45), Color(0.78, 0.65, 0.39, 0.8 * fade), 0.6)
			draw_circle(Vector2(-3.2, 0.0), 0.65, Color(0.28, 0.20, 0.10, 0.9 * fade))
		EffectKind.TRACER:
			draw_line(Vector2.ZERO, Vector2(22, 0), Color(1.0, 0.75, 0.3, fade), 2.0)
